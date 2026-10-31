// ignore_for_file: prefer_initializing_formals
import 'package:field_app/core/logging/app_logger.dart';
import 'package:field_app/data/power/power_status.dart';
import 'package:field_app/domain/sync_policy.dart';
import 'package:field_app/sync/outbox_drainer.dart';
import 'package:field_app/sync/triggers/reachability_probe.dart';

enum BackgroundOutcome { done, moreWork, deferred, retry }

final class BackgroundSyncResult {
  const BackgroundSyncResult({
    required this.outcome,
    required this.decision,
    this.acked = 0,
    this.followUp,
  });
  final BackgroundOutcome outcome;
  final SyncDecision decision;
  final int acked;
  final Duration? followUp;
}

/// One battery-aware background sync run.
///
/// Reads power and network, asks the policy how much to spend, drains the
/// outbox accordingly, pulls remote changes once the queue is finished.
/// NEVER calls recoverAfterCrash (inflight rows may belong to the open
/// app). Media uploads are not part of a background run.
final class BackgroundSyncRunner {
  BackgroundSyncRunner({
    required Future<PowerSnapshot> Function() readPower,
    required BackgroundSyncPolicy policy,
    required ReachabilityProbe probe,
    required OutboxDrainer Function(int? maxOps) drainerFor,
    required Future<void> Function() pull,
  })  : _readPower = readPower,
        _policy = policy,
        _probe = probe,
        _drainerFor = drainerFor,
        _pull = pull;

  factory BackgroundSyncRunner.withSource({
    required PowerStatusSource power,
    required BackgroundSyncPolicy policy,
    required ReachabilityProbe probe,
    required OutboxDrainer Function(int? maxOps) drainerFor,
    required Future<void> Function() pull,
  }) {
    return BackgroundSyncRunner(
      readPower: power.read,
      policy: policy,
      probe: probe,
      drainerFor: drainerFor,
      pull: pull,
    );
  }

  final Future<PowerSnapshot> Function() _readPower;
  final BackgroundSyncPolicy _policy;
  final ReachabilityProbe _probe;
  final OutboxDrainer Function(int? maxOps) _drainerFor;
  final Future<void> Function() _pull;
  final AppLogger _log = AppLogger('sync.background');

  Future<BackgroundSyncResult> run() async {
    PowerSnapshot snapshot;
    try {
      snapshot = await _readPower();
    } on Object {
      snapshot = PowerSnapshot.unknown;
    }
    final SyncDecision decision = _policy.decide(snapshot);
    _log.info(
      'background sync decision',
      fields: <String, Object?>{'status': decision.kind.name},
    );
    if (decision.kind == SyncDecisionKind.defer) {
      return BackgroundSyncResult(
        outcome: BackgroundOutcome.deferred,
        decision: decision,
      );
    }
    bool reachable;
    try {
      reachable = await _probe.ping();
    } on Object {
      reachable = false;
    }
    if (!reachable) {
      return BackgroundSyncResult(
        outcome: BackgroundOutcome.retry,
        decision: decision,
      );
    }
    final DrainSummary summary;
    try {
      final OutboxDrainer drainer = _drainerFor(decision.maxOps);
      summary = await drainer.drain();
    } on Object catch (error) {
      _log.severe('background drain failed: ${error.runtimeType}');
      return BackgroundSyncResult(
        outcome: BackgroundOutcome.retry,
        decision: decision,
      );
    }
    switch (summary.stop) {
      case DrainStop.limitReached:
        return BackgroundSyncResult(
          outcome: BackgroundOutcome.moreWork,
          decision: decision,
          acked: summary.acked,
          followUp: decision.followUp,
        );
      case DrainStop.retryableFailure:
      case DrainStop.persistFailure:
        return BackgroundSyncResult(
          outcome: BackgroundOutcome.retry,
          decision: decision,
          acked: summary.acked,
        );
      case DrainStop.queueEmpty:
      case DrainStop.backoffPending:
        break;
    }
    try {
      await _pull();
    } on Object catch (error) {
      _log.warning('background pull failed: ${error.runtimeType}');
    }
    return BackgroundSyncResult(
      outcome: BackgroundOutcome.done,
      decision: decision,
      acked: summary.acked,
    );
  }
}
