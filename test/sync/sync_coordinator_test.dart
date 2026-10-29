import 'dart:async';

import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/sync/outbox_drainer.dart';
import 'package:field_app/sync/outbox_store.dart';
import 'package:field_app/sync/sync_coordinator.dart';
import 'package:field_app/sync/triggers/outbox_signals.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_sync_api.dart';
import '../support/fake_triggers.dart';
import '../support/test_env.dart';

void main() {
  late TestEnv env;
  late FakeServer server;
  late FakeConnectivity connectivity;
  late FakeProbe probe;
  late ManualScheduler scheduler;
  late StreamController<void> signals;
  late OutboxDrainer drainer;
  late SyncCoordinator coordinator;

  setUp(() {
    env = TestEnv.create();
    server = FakeServer();
    connectivity = FakeConnectivity();
    probe = FakeProbe();
    scheduler = ManualScheduler(env.clock);
    signals = StreamController<void>.broadcast();
    drainer = OutboxDrainer(
      store: OutboxStore(db: env.db),
      api: server,
      clock: env.clock,
      random: seededRandom(),
    );
    coordinator = SyncCoordinator(
      drainer: drainer,
      connectivity: connectivity,
      probe: probe,
      scheduler: scheduler,
      clock: env.clock,
      random: seededRandom(3),
      hasPendingWork: () => outboxHasPendingWork(env.db),
      writeSignals: signals.stream,
    );
    scheduler.settle = coordinator.settled;
  });

  tearDown(() async {
    await coordinator.dispose();
    await connectivity.close();
    await signals.close();
    await env.dispose();
  });

  Future<String> newForm(String n) =>
      env.forms.createForm(name: n, definitionJson: '{}');

  Future<void> startAndSettle() async {
    await coordinator.start();
    await coordinator.settled();
  }

  test('start recovers and drains interrupted op once', () async {
    await newForm('S');
    final OutboxOp op = (await env.outbox()).single;
    await OutboxStore(db: env.db).markInflight(op);
    await startAndSettle();
    expect(await env.outbox(), isEmpty);
    expect(server.appliedCount, 1);
  });

  test('post-write debounced: one attempt after quiet period', () async {
    await startAndSettle();
    final int base = probe.pingCount;
    await newForm('A');
    signals.add(null);
    await pumpEventQueue();
    await scheduler.advance(const Duration(milliseconds: 1500));
    signals.add(null);
    await pumpEventQueue();
    await scheduler.advance(const Duration(milliseconds: 1999));
    expect(server.pushLog, isEmpty);
    await scheduler.advance(const Duration(milliseconds: 1));
    expect(server.pushLog, hasLength(1));
    expect(probe.pingCount, base + 1);
  });

  test('offline write does not ping, heartbeat armed', () async {
    connectivity.link = false;
    probe.reachable = false;
    await startAndSettle();
    final int base = probe.pingCount;
    await newForm('A');
    signals.add(null);
    await pumpEventQueue();
    await scheduler.advance(const Duration(seconds: 2));
    await coordinator.settled();
    expect(probe.pingCount, base);
    expect(server.pushLog, isEmpty);
  });

  test('connectivity restored syncs immediately', () async {
    await newForm('A');
    connectivity.link = false;
    probe.reachable = false;
    await startAndSettle();
    expect(server.pushLog, isEmpty);
    probe.reachable = true;
    connectivity.emit(true);
    await pumpEventQueue();
    await coordinator.settled();
    expect(await env.outbox(), isEmpty);
    expect(server.appliedCount, 1);
  });

  test('OS link flag alone does not drain: probe decides', () async {
    await newForm('A');
    connectivity.link = true;
    probe.reachable = false;
    await startAndSettle();
    expect(server.pushLog, isEmpty);
    expect(await env.outbox(), hasLength(1));
  });

  test('retryable failure arms wake at persisted retry time', () async {
    await newForm('A');
    server.script.add(const FakeStep.retryLater(503));
    await startAndSettle();
    expect(server.pushLog, hasLength(1));
    await scheduler.advance(const Duration(minutes: 10));
    expect(server.pushLog, hasLength(2));
  });

  test('simultaneous requests coalesce', () async {
    await startAndSettle();
    await newForm('A');
    final Completer<void> gate = Completer<void>();
    server.gate = gate;
    final List<Future<void>> calls = <Future<void>>[
      coordinator.requestSync(SyncReason.resume),
      coordinator.requestSync(SyncReason.resume),
      coordinator.requestSync(SyncReason.connectivityRestored),
    ];
    await pumpUntil(() => server.pushLog.isNotEmpty);
    gate.complete();
    await Future.wait(calls);
    expect(server.maxConcurrent, 1);
    expect(server.appliedCount, 1);
  });

  test('dispose cancels timers and ignores later triggers', () async {
    await newForm('A');
    probe.reachable = false;
    await startAndSettle();
    final int base = probe.pingCount;
    await coordinator.dispose();
    signals.add(null);
    connectivity.emit(true);
    await pumpEventQueue();
    await scheduler.advance(const Duration(minutes: 10));
    await coordinator.requestSync(SyncReason.manual);
    expect(probe.pingCount, base);
  });

  test('start cannot be called twice', () async {
    await startAndSettle();
    await expectLater(coordinator.start(), throwsStateError);
  });
}
