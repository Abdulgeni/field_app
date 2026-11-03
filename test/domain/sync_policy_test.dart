import 'package:field_app/domain/sync_policy.dart';
import 'package:flutter_test/flutter_test.dart';

SyncDecision decide(
  NetworkKind network, {
  int? battery,
  bool charging = false,
  bool saver = false,
  BackgroundSyncPolicy policy = const BackgroundSyncPolicy(),
}) {
  return policy.decide(
    PowerSnapshot(
      network: network,
      charging: charging,
      batteryPercent: battery,
      batterySaver: saver,
    ),
  );
}

void main() {
  test('with no network nothing is done, even while charging', () {
    for (final bool charging in <bool>[false, true]) {
      final SyncDecision d = decide(
        NetworkKind.none,
        battery: 90,
        charging: charging,
      );
      expect(d.kind, SyncDecisionKind.defer);
      expect(d.reason, DecisionReason.noNetwork);
    }
  });

  test('charging drains fully on any network', () {
    for (final NetworkKind network in <NetworkKind>[
      NetworkKind.wifi,
      NetworkKind.cellular,
    ]) {
      final SyncDecision d = decide(network, battery: 40, charging: true);
      expect(d.kind, SyncDecisionKind.fullDrain);
      expect(d.reason, DecisionReason.charging);
      expect(d.maxOps, isNull);
    }
  });

  test('charging wins even over a critically low battery', () {
    expect(
      decide(NetworkKind.cellular, battery: 3, charging: true).kind,
      SyncDecisionKind.fullDrain,
    );
  });

  test('Wi-Fi with a healthy battery drains fully', () {
    final SyncDecision d = decide(NetworkKind.wifi, battery: 80);
    expect(d.kind, SyncDecisionKind.fullDrain);
    expect(d.reason, DecisionReason.wifiHealthyBattery);
  });

  test('the Wi-Fi threshold is strictly above 50 percent', () {
    expect(
      decide(NetworkKind.wifi, battery: 51).kind,
      SyncDecisionKind.fullDrain,
    );
    expect(decide(NetworkKind.wifi, battery: 50).kind, SyncDecisionKind.chunk);
  });

  test('battery saver turns a Wi-Fi full drain into a chunk', () {
    final SyncDecision d = decide(NetworkKind.wifi, battery: 90, saver: true);
    expect(d.kind, SyncDecisionKind.chunk);
    expect(d.reason, DecisionReason.limitedBudget);
  });

  test('cellular sends a chunk of 10 ops with a follow-up', () {
    final SyncDecision d = decide(NetworkKind.cellular, battery: 90);
    expect(d.kind, SyncDecisionKind.chunk);
    expect(d.maxOps, 10);
    expect(d.followUp, const Duration(minutes: 15));
  });

  test('Wi-Fi with a lower battery sends a chunk', () {
    final SyncDecision d = decide(NetworkKind.wifi, battery: 30);
    expect(d.kind, SyncDecisionKind.chunk);
    expect(d.maxOps, 10);
  });

  test('a critically low battery defers on every network', () {
    for (final NetworkKind network in <NetworkKind>[
      NetworkKind.wifi,
      NetworkKind.cellular,
    ]) {
      final SyncDecision d = decide(network, battery: 15);
      expect(d.kind, SyncDecisionKind.defer, reason: network.name);
      expect(d.reason, DecisionReason.batteryCritical);
      expect(d.followUp, isNull);
    }
  });

  test('one percent above critical is a chunk, not a deferral', () {
    expect(
      decide(NetworkKind.cellular, battery: 16).kind,
      SyncDecisionKind.chunk,
    );
  });

  test(
    'an unknown battery level counts as not above the full-drain threshold',
    () {
      expect(decide(NetworkKind.wifi).kind, SyncDecisionKind.chunk);
      expect(decide(NetworkKind.cellular).kind, SyncDecisionKind.chunk);
    },
  );

  test('the conservative unknown snapshot produces a chunk', () {
    final SyncDecision d = const BackgroundSyncPolicy().decide(
      PowerSnapshot.unknown,
    );
    expect(d.kind, SyncDecisionKind.chunk);
  });

  test('custom thresholds and chunk size are respected', () {
    const BackgroundSyncPolicy policy = BackgroundSyncPolicy(
      fullDrainAbovePercent: 70,
      criticalAtOrBelowPercent: 30,
      chunkOps: 3,
      chunkFollowUp: Duration(minutes: 5),
    );
    expect(
      decide(NetworkKind.wifi, battery: 71, policy: policy).kind,
      SyncDecisionKind.fullDrain,
    );
    expect(decide(NetworkKind.wifi, battery: 60, policy: policy).maxOps, 3);
    expect(
      decide(NetworkKind.wifi, battery: 60, policy: policy).followUp,
      const Duration(minutes: 5),
    );
    expect(
      decide(NetworkKind.wifi, battery: 30, policy: policy).kind,
      SyncDecisionKind.defer,
    );
  });

  test('a misconfigured policy is rejected', () {
    for (final BackgroundSyncPolicy bad in <BackgroundSyncPolicy>[
      const BackgroundSyncPolicy(chunkOps: 0),
      const BackgroundSyncPolicy(
        fullDrainAbovePercent: 10,
        criticalAtOrBelowPercent: 20,
      ),
      const BackgroundSyncPolicy(fullDrainAbovePercent: 100),
      const BackgroundSyncPolicy(criticalAtOrBelowPercent: -1),
      const BackgroundSyncPolicy(chunkFollowUp: Duration.zero),
    ]) {
      expect(() => bad.decide(PowerSnapshot.unknown), throwsArgumentError);
    }
  });
}
