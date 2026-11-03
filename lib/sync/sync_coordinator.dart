// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import 'dart:math';

import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/core/logging/app_logger.dart';
import 'package:field_app/core/scheduler/scheduler.dart';
import 'package:field_app/sync/backoff.dart';
import 'package:field_app/sync/outbox_drainer.dart';
import 'package:field_app/sync/triggers/connectivity_source.dart';
import 'package:field_app/sync/triggers/reachability_probe.dart';

enum SyncReason {
  startup,
  postWrite,
  resume,
  connectivityRestored,
  heartbeat,
  backoffDue,
  manual,
}

/// Decides WHEN to drain, pull and upload. The drainer, pull worker and
/// media uploader decide how. Runs all three after each attempt, isolated.
final class SyncCoordinator {
  SyncCoordinator({
    required OutboxDrainer drainer,
    required ConnectivitySource connectivity,
    required ReachabilityProbe probe,
    required Scheduler scheduler,
    required Clock clock,
    required Random random,
    required Future<bool> Function() hasPendingWork,
    required Stream<void> writeSignals,
    Future<void> Function()? pull,
    Future<DateTime?> Function()? uploadMedia,
    Duration debounce = defaultDebounce,
    BackoffPolicy heartbeatPolicy = defaultHeartbeatPolicy,
  }) : _drainer = drainer,
       _connectivity = connectivity,
       _probe = probe,
       _scheduler = scheduler,
       _clock = clock,
       _random = random,
       _hasPendingWork = hasPendingWork,
       _writeSignals = writeSignals,
       _pull = pull,
       _uploadMedia = uploadMedia,
       _debounce = debounce,
       _heartbeatPolicy = heartbeatPolicy;

  static const Duration defaultDebounce = Duration(seconds: 2);
  static const BackoffPolicy defaultHeartbeatPolicy = BackoffPolicy(
    baseDelay: Duration(seconds: 15),
    maxDelay: Duration(minutes: 5),
  );

  final OutboxDrainer _drainer;
  final ConnectivitySource _connectivity;
  final ReachabilityProbe _probe;
  final Scheduler _scheduler;
  final Clock _clock;
  final Random _random;
  final Future<bool> Function() _hasPendingWork;
  final Stream<void> _writeSignals;
  final Future<void> Function()? _pull;
  final Future<DateTime?> Function()? _uploadMedia;
  final Duration _debounce;
  final BackoffPolicy _heartbeatPolicy;
  final AppLogger _log = AppLogger('sync.trigger');

  final List<StreamSubscription<Object?>> _subscriptions =
      <StreamSubscription<Object?>>[];
  final Set<SyncReason> _reasons = <SyncReason>{};
  ScheduledTask? _debounceTask;
  ScheduledTask? _wakeTask;
  ScheduledTask? _mediaWakeTask;
  ScheduledTask? _heartbeatTask;
  Future<void>? _attempt;
  bool _again = false;
  bool _started = false;
  bool _disposed = false;
  int _failedChecks = 0;

  Future<void> start() async {
    if (_started || _disposed) {
      throw StateError('SyncCoordinator cannot be started again');
    }
    _started = true;
    try {
      await _drainer.recoverAfterCrash();
    } on Object catch (error) {
      _log.severe('crash recovery failed: ${error.runtimeType}');
    }
    if (_disposed) return;
    _subscriptions
      ..add(
        _connectivity.linkChanges.listen(
          (bool hasLink) {
            if (hasLink) {
              unawaited(requestSync(SyncReason.connectivityRestored));
            }
          },
          onError: (Object e) =>
              _log.warning('connectivity stream error: ${e.runtimeType}'),
        ),
      )
      ..add(
        _writeSignals.listen(
          (_) => unawaited(requestSync(SyncReason.postWrite)),
          onError: (Object e) =>
              _log.warning('write signal error: ${e.runtimeType}'),
        ),
      );
    unawaited(requestSync(SyncReason.startup));
  }

  Future<void> requestSync(SyncReason reason) {
    if (_disposed) return Future<void>.value();
    if (reason == SyncReason.postWrite) {
      _debounceTask?.cancel();
      _debounceTask = _scheduler.schedule(_debounce, () {
        _debounceTask = null;
        unawaited(_attemptSync(SyncReason.postWrite));
      });
      return Future<void>.value();
    }
    return _attemptSync(reason);
  }

  Future<void> settled() async {
    while (true) {
      final Future<void>? running = _attempt;
      if (running == null) return;
      await running;
    }
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _debounceTask?.cancel();
    _wakeTask?.cancel();
    _mediaWakeTask?.cancel();
    _heartbeatTask?.cancel();
    _debounceTask = null;
    _wakeTask = null;
    _mediaWakeTask = null;
    _heartbeatTask = null;
    for (final StreamSubscription<Object?> s in _subscriptions) {
      await s.cancel();
    }
    _subscriptions.clear();
    await settled();
  }

  Future<void> _attemptSync(SyncReason reason) {
    if (_disposed) return Future<void>.value();
    _reasons.add(reason);
    final Future<void>? running = _attempt;
    if (running != null) {
      _again = true;
      return running;
    }
    final Future<void> run = _runAttempts();
    _attempt = run;
    return run;
  }

  Future<void> _runAttempts() async {
    try {
      do {
        _again = false;
        await _attemptOnce();
      } while (_again && !_disposed);
    } on Object catch (error) {
      _log.severe('sync attempt failed unexpectedly: ${error.runtimeType}');
    } finally {
      _attempt = null;
    }
  }

  Future<void> _attemptOnce() async {
    final Set<SyncReason> reasons = Set<SyncReason>.of(_reasons);
    _reasons.clear();
    final bool hasLink = await _safeHasLink();
    final bool onlyPostWrite =
        reasons.isNotEmpty &&
        reasons.every((SyncReason r) => r == SyncReason.postWrite);
    if (!hasLink && onlyPostWrite) {
      await _ensureHeartbeat();
      return;
    }
    bool reachable;
    try {
      reachable = await _probe.ping();
    } on Object {
      reachable = false;
    }
    if (!reachable) {
      _failedChecks++;
      _log.info(
        'server not reachable',
        fields: <String, Object?>{'attemptCount': _failedChecks},
      );
      await _rearmHeartbeat();
      return;
    }
    _failedChecks = 0;
    _cancelHeartbeat();
    final DrainSummary summary;
    try {
      summary = await _drainer.drain();
    } on Object catch (error) {
      _log.severe('drain failed: ${error.runtimeType}');
      _failedChecks++;
      await _rearmHeartbeat();
      return;
    }
    _log.info(
      'drain finished',
      fields: <String, Object?>{
        'count': summary.acked,
        'status': summary.stop.name,
      },
    );
    _applySummary(summary);
    await _runPull();
    await _runMedia();
  }

  Future<void> _runPull() async {
    final Future<void> Function()? pull = _pull;
    if (pull == null || _disposed) return;
    try {
      await pull();
    } on Object catch (error) {
      _log.severe('pull failed: ${error.runtimeType}');
    }
  }

  Future<void> _runMedia() async {
    final Future<DateTime?> Function()? upload = _uploadMedia;
    if (upload == null || _disposed) return;
    try {
      final DateTime? next = await upload();
      if (next == null) {
        _mediaWakeTask?.cancel();
        _mediaWakeTask = null;
      } else {
        _armMediaWake(next);
      }
    } on Object catch (error) {
      _log.severe('media upload failed: ${error.runtimeType}');
    }
  }

  void _applySummary(DrainSummary summary) {
    switch (summary.stop) {
      case DrainStop.queueEmpty:
      case DrainStop.limitReached:
        _wakeTask?.cancel();
        _wakeTask = null;
      case DrainStop.backoffPending:
      case DrainStop.retryableFailure:
      case DrainStop.persistFailure:
        final DateTime? next = summary.nextAttemptAt;
        if (next != null) _armWake(next);
    }
  }

  void _armWake(DateTime next) {
    if (_disposed) return;
    _wakeTask?.cancel();
    _wakeTask = _scheduler.schedule(_delayUntil(next), () {
      _wakeTask = null;
      unawaited(requestSync(SyncReason.backoffDue));
    });
  }

  void _armMediaWake(DateTime next) {
    if (_disposed) return;
    _mediaWakeTask?.cancel();
    _mediaWakeTask = _scheduler.schedule(_delayUntil(next), () {
      _mediaWakeTask = null;
      unawaited(requestSync(SyncReason.backoffDue));
    });
  }

  Duration _delayUntil(DateTime next) {
    final Duration delay = next.difference(_clock.now());
    return delay.isNegative ? Duration.zero : delay;
  }

  Future<void> _ensureHeartbeat() async {
    if (_heartbeatTask?.isActive ?? false) return;
    await _armHeartbeat();
  }

  Future<void> _rearmHeartbeat() async {
    _cancelHeartbeat();
    await _armHeartbeat();
  }

  Future<void> _armHeartbeat() async {
    if (_disposed || !await _safeHasPending() || _disposed) return;
    final Duration delay = computeBackoff(
      attemptCount: _failedChecks < 1 ? 1 : _failedChecks,
      policy: _heartbeatPolicy,
      random: _random,
    );
    _heartbeatTask = _scheduler.schedule(delay, () {
      _heartbeatTask = null;
      unawaited(requestSync(SyncReason.heartbeat));
    });
  }

  void _cancelHeartbeat() {
    _heartbeatTask?.cancel();
    _heartbeatTask = null;
  }

  Future<bool> _safeHasLink() async {
    try {
      return await _connectivity.hasLink();
    } on Object {
      return true;
    }
  }

  Future<bool> _safeHasPending() async {
    try {
      return await _hasPendingWork();
    } on Object {
      return true;
    }
  }
}
