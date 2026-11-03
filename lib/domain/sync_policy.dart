enum NetworkKind { none, wifi, cellular }

/// What the device could tell us about power and network.
final class PowerSnapshot {
  const PowerSnapshot({
    required this.network,
    required this.charging,
    this.batteryPercent,
    this.batterySaver = false,
  });

  /// The conservative reading used when power info cannot be read.
  static const PowerSnapshot unknown = PowerSnapshot(
    network: NetworkKind.cellular,
    charging: false,
  );

  final NetworkKind network;
  final int? batteryPercent;
  final bool charging;
  final bool batterySaver;
}

enum SyncDecisionKind { fullDrain, chunk, defer }

/// Why a decision was made.
enum DecisionReason {
  charging,
  wifiHealthyBattery,
  limitedBudget,
  noNetwork,
  batteryCritical,
}

/// The outcome of the policy.
final class SyncDecision {
  const SyncDecision(this.kind, this.reason, {this.maxOps, this.followUp});
  final SyncDecisionKind kind;
  final DecisionReason reason;
  final int? maxOps;
  final Duration? followUp;
}

/// Decides how much a BACKGROUND sync run may spend.
///
/// Rules, in order: no network defers; charging drains fully; critically
/// low battery defers; Wi-Fi with healthy battery and no saver drains
/// fully; everything else sends a small chunk and returns later.
final class BackgroundSyncPolicy {
  const BackgroundSyncPolicy({
    this.fullDrainAbovePercent = 50,
    this.criticalAtOrBelowPercent = 15,
    this.chunkOps = 10,
    this.chunkFollowUp = const Duration(minutes: 15),
  });

  final int fullDrainAbovePercent;
  final int criticalAtOrBelowPercent;
  final int chunkOps;
  final Duration chunkFollowUp;

  SyncDecision decide(PowerSnapshot snapshot) {
    _validate();
    if (snapshot.network == NetworkKind.none) {
      return const SyncDecision(
        SyncDecisionKind.defer,
        DecisionReason.noNetwork,
      );
    }
    if (snapshot.charging) {
      return const SyncDecision(
        SyncDecisionKind.fullDrain,
        DecisionReason.charging,
      );
    }
    final int battery = snapshot.batteryPercent ?? fullDrainAbovePercent;
    if (battery <= criticalAtOrBelowPercent) {
      return const SyncDecision(
        SyncDecisionKind.defer,
        DecisionReason.batteryCritical,
      );
    }
    if (snapshot.network == NetworkKind.wifi &&
        battery > fullDrainAbovePercent &&
        !snapshot.batterySaver) {
      return const SyncDecision(
        SyncDecisionKind.fullDrain,
        DecisionReason.wifiHealthyBattery,
      );
    }
    return SyncDecision(
      SyncDecisionKind.chunk,
      DecisionReason.limitedBudget,
      maxOps: chunkOps,
      followUp: chunkFollowUp,
    );
  }

  void _validate() {
    if (criticalAtOrBelowPercent < 0 ||
        fullDrainAbovePercent <= criticalAtOrBelowPercent ||
        fullDrainAbovePercent >= 100) {
      throw ArgumentError('invalid battery thresholds');
    }
    if (chunkOps < 1) {
      throw ArgumentError('chunkOps must be at least 1');
    }
    if (chunkFollowUp <= Duration.zero) {
      throw ArgumentError('chunkFollowUp must be positive');
    }
  }
}
