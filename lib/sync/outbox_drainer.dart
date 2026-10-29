// ignore_for_file: prefer_initializing_formals
import 'dart:math';

import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/core/logging/app_logger.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/remote/sync_api.dart';
import 'package:field_app/sync/backoff.dart';
import 'package:field_app/sync/outbox_store.dart';

enum DrainStop { queueEmpty, backoffPending, retryableFailure, persistFailure }

final class DrainSummary {
  const DrainSummary({
    required this.acked,
    required this.deadLettered,
    required this.retriesScheduled,
    required this.stop,
    this.nextAttemptAt,
  });
  final int acked;
  final int deadLettered;
  final int retriesScheduled;
  final DrainStop stop;
  final DateTime? nextAttemptAt;
}

class _PassResult {
  const _PassResult(
    this.acked,
    this.deadLettered,
    this.retries,
    this.stop,
    this.nextAttemptAt,
  );
  final int acked;
  final int deadLettered;
  final int retries;
  final DrainStop stop;
  final DateTime? nextAttemptAt;
}

final class OutboxDrainer {
  OutboxDrainer({
    required this._store,
    required this._api,
    required this._clock,
    required this._random,
    this._policy = const BackoffPolicy(),
  });

  final OutboxStore _store;
  final SyncApi _api;
  final Clock _clock;
  final Random _random;
  final BackoffPolicy _policy;
  final AppLogger _log = AppLogger('sync');

  Future<DrainSummary>? _running;
  bool _rerun = false;
  int _loopsStarted = 0;

  int get loopsStarted => _loopsStarted;

  Future<DrainSummary> drain() {
    final Future<DrainSummary>? running = _running;
    if (running != null) {
      _rerun = true;
      return running;
    }
    _loopsStarted++;
    final Future<DrainSummary> loop = _runLoop();
    _running = loop;
    return loop;
  }

  Future<int> recoverAfterCrash() async {
    if (_running != null) {
      throw StateError('cannot recover while a drain is running');
    }
    final int count = await _store.recoverInflight();
    if (count > 0) {
      _log.info(
        'recovered interrupted ops',
        fields: <String, Object?>{'count': count},
      );
    }
    return count;
  }

  Future<DrainSummary> _runLoop() async {
    int acked = 0;
    int dead = 0;
    int retries = 0;
    DrainStop stop = DrainStop.queueEmpty;
    DateTime? next;
    try {
      do {
        _rerun = false;
        final _PassResult pass = await _pass();
        acked += pass.acked;
        dead += pass.deadLettered;
        retries += pass.retries;
        stop = pass.stop;
        next = pass.nextAttemptAt;
      } while (_rerun);
      return DrainSummary(
        acked: acked,
        deadLettered: dead,
        retriesScheduled: retries,
        stop: stop,
        nextAttemptAt: next,
      );
    } finally {
      _running = null;
    }
  }

  Future<_PassResult> _pass() async {
    int acked = 0;
    int dead = 0;
    const int retries = 0;
    while (true) {
      final OutboxOp? op = await _store.nextPending();
      if (op == null) {
        return _PassResult(acked, dead, retries, DrainStop.queueEmpty, null);
      }
      final DateTime? due = op.nextAttemptAt;
      if (due != null && due.isAfter(_clock.now())) {
        return _PassResult(acked, dead, retries, DrainStop.backoffPending, due);
      }
      if (!await _store.markInflight(op)) {
        continue;
      }
      final int attempt = op.attemptCount + 1;
      final Map<String, Object?> fields = <String, Object?>{
        'opId': op.opId,
        'entityType': op.entityType.name,
        'attemptCount': attempt,
        'seq': op.seq,
      };
      final PushOutcome outcome = await _send(op);
      switch (outcome) {
        case final PushAck ack:
          try {
            await _store.applyAck(op, ack);
          } on Object catch (error) {
            _log.severe(
              'ack could not be persisted: ${error.runtimeType}',
              fields: fields,
            );
            final DateTime retryAt = _clock.now().add(
              computeBackoff(
                attemptCount: attempt,
                policy: _policy,
                random: _random,
              ),
            );
            await _tryScheduleRetry(op, retryAt, 'could not record ack');
            return _PassResult(
              acked,
              dead,
              retries + 1,
              DrainStop.persistFailure,
              retryAt,
            );
          }
          acked++;
          _log.info('op acknowledged', fields: fields);
        case final PushRejected rejected:
          await _store.deadLetter(op, _rejectionReason(rejected));
          dead++;
          _log.warning(
            'op dead-lettered',
            fields: <String, Object?>{
              ...fields,
              'statusCode': rejected.statusCode,
            },
          );
        case final PushRetryLater retry:
          final Duration delay = computeBackoff(
            attemptCount: attempt,
            policy: _policy,
            random: _random,
            retryAfter: retry.retryAfter,
          );
          final DateTime retryAt = _clock.now().add(delay);
          await _store.scheduleRetry(
            op,
            nextAttemptAt: retryAt,
            reason: _retryReason(retry),
          );
          _log.info(
            'op will be retried',
            fields: <String, Object?>{
              ...fields,
              'statusCode': retry.statusCode,
              'durationMs': delay.inMilliseconds,
            },
          );
          return _PassResult(
            acked,
            dead,
            retries + 1,
            DrainStop.retryableFailure,
            retryAt,
          );
      }
    }
  }

  Future<PushOutcome> _send(OutboxOp op) async {
    try {
      return await _api.push(_toRequest(op));
    } on Object catch (error) {
      return PushRetryLater(reason: error.runtimeType.toString());
    }
  }

  Future<void> _tryScheduleRetry(
    OutboxOp op,
    DateTime nextAttemptAt,
    String reason,
  ) async {
    try {
      await _store.scheduleRetry(
        op,
        nextAttemptAt: nextAttemptAt,
        reason: reason,
      );
    } on Object catch (error) {
      _log.severe('could not reschedule op: ${error.runtimeType}');
    }
  }

  PushRequest _toRequest(OutboxOp op) => PushRequest(
    opId: op.opId,
    entityType: op.entityType,
    entityId: op.entityId,
    opType: op.opType,
    payload: op.payload,
    baseServerVersion: op.baseServerVersion,
    clientTs: op.clientTs,
    deviceId: op.deviceId,
    userId: op.userId,
    appVersion: op.appVersion,
  );

  String _rejectionReason(PushRejected r) {
    final String t = r.reason.trim();
    return t.isEmpty ? 'HTTP ${r.statusCode}' : 'HTTP ${r.statusCode}: $t';
  }

  String _retryReason(PushRetryLater r) {
    final String t = r.reason.trim();
    if (t.isNotEmpty) return t;
    return r.statusCode == null ? 'network error' : 'HTTP ${r.statusCode}';
  }
}
