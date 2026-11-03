import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/domain/sync_policy.dart';
import 'package:field_app/sync/background_sync.dart';
import 'package:field_app/sync/outbox_drainer.dart';
import 'package:field_app/sync/outbox_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/background_fakes.dart';
import '../support/fake_sync_api.dart';
import '../support/fake_triggers.dart';
import '../support/test_env.dart';

void main() {
  late TestEnv env;
  late FakeServer server;
  late FakeProbe probe;
  late FakePowerSource power;
  late int pulls;
  late List<int?> limitsRequested;
  late BackgroundSyncRunner runner;

  const PowerSnapshot wifiHealthy = PowerSnapshot(
    network: NetworkKind.wifi,
    charging: false,
    batteryPercent: 90,
  );
  const PowerSnapshot cellular = PowerSnapshot(
    network: NetworkKind.cellular,
    charging: false,
    batteryPercent: 80,
  );

  setUp(() {
    env = TestEnv.create();
    server = FakeServer();
    probe = FakeProbe();
    power = FakePowerSource(wifiHealthy);
    pulls = 0;
    limitsRequested = <int?>[];
    runner = BackgroundSyncRunner.withSource(
      power: power,
      policy: const BackgroundSyncPolicy(),
      probe: probe,
      drainerFor: (int? maxOps) {
        limitsRequested.add(maxOps);
        return OutboxDrainer(
          store: OutboxStore(db: env.db),
          api: server,
          clock: env.clock,
          random: seededRandom(),
          maxOpsPerDrain: maxOps,
        );
      },
      pull: () async => pulls++,
    );
  });
  tearDown(() => env.dispose());

  Future<void> forms(int count) async {
    for (int i = 0; i < count; i++) {
      await env.forms.createForm(name: 'F$i', definitionJson: '{}');
    }
  }

  test(
    'Wi-Fi with a healthy battery drains everything and then pulls',
    () async {
      await forms(25);
      final BackgroundSyncResult result = await runner.run();
      expect(result.outcome, BackgroundOutcome.done);
      expect(result.decision.kind, SyncDecisionKind.fullDrain);
      expect(result.acked, 25);
      expect(await env.outbox(), isEmpty);
      expect(pulls, 1);
      expect(limitsRequested, <int?>[null]);
    },
  );

  test('cellular sends a chunk of 10 and asks for a follow-up', () async {
    power.snapshot = cellular;
    await forms(25);
    final BackgroundSyncResult first = await runner.run();
    final BackgroundSyncResult second = await runner.run();
    final BackgroundSyncResult third = await runner.run();
    expect(first.outcome, BackgroundOutcome.moreWork);
    expect(first.acked, 10);
    expect(first.followUp, const Duration(minutes: 15));
    expect(second.outcome, BackgroundOutcome.moreWork);
    expect(second.acked, 10);
    expect(third.outcome, BackgroundOutcome.done);
    expect(third.acked, 5);
    expect(pulls, 1);
    expect(await env.outbox(), isEmpty);
  });

  test(
    'a critically low battery defers: nothing is pinged, sent or pulled',
    () async {
      power.snapshot = const PowerSnapshot(
        network: NetworkKind.wifi,
        charging: false,
        batteryPercent: 10,
      );
      await forms(3);
      final BackgroundSyncResult result = await runner.run();
      expect(result.outcome, BackgroundOutcome.deferred);
      expect(probe.pingCount, 0);
      expect(server.pushLog, isEmpty);
      expect(pulls, 0);
    },
  );

  test('no network defers', () async {
    power.snapshot = const PowerSnapshot(
      network: NetworkKind.none,
      charging: true,
      batteryPercent: 90,
    );
    final BackgroundSyncResult result = await runner.run();
    expect(result.outcome, BackgroundOutcome.deferred);
    expect(probe.pingCount, 0);
  });

  test('an unreachable server asks for a retry and sends nothing', () async {
    probe.reachable = false;
    await forms(2);
    final BackgroundSyncResult result = await runner.run();
    expect(result.outcome, BackgroundOutcome.retry);
    expect(server.pushLog, isEmpty);
    expect(pulls, 0);
  });

  test(
    'a retryable server failure asks for a retry and skips the pull',
    () async {
      await forms(2);
      server.script.add(const FakeStep.retryLater(503));
      final BackgroundSyncResult result = await runner.run();
      expect(result.outcome, BackgroundOutcome.retry);
      expect(pulls, 0);
    },
  );

  test('a poison op is dead-lettered and the run finishes normally', () async {
    await forms(3);
    server.script.add(const FakeStep.reject(422, reason: 'bad'));
    final BackgroundSyncResult result = await runner.run();
    expect(result.outcome, BackgroundOutcome.done);
    expect(result.acked, 2);
    expect(pulls, 1);
  });

  test(
    'when power cannot be read the conservative chunk policy applies',
    () async {
      power.failure = Exception('no battery info');
      await forms(15);
      final BackgroundSyncResult result = await runner.run();
      expect(result.outcome, BackgroundOutcome.moreWork);
      expect(result.acked, 10);
      expect(limitsRequested, <int?>[10]);
    },
  );

  test(
    'an op the open app is sending (inflight) is never reset or re-sent',
    () async {
      await forms(1);
      final OutboxOp op = (await env.outbox()).single;
      await OutboxStore(db: env.db).markInflight(op);
      final BackgroundSyncResult result = await runner.run();
      expect(result.outcome, BackgroundOutcome.done);
      expect(server.pushLog, isEmpty);
      expect((await env.outbox()).single.status, OutboxStatus.inflight);
    },
  );
}
