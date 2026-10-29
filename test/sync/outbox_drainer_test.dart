import 'dart:async';

import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/sync/outbox_drainer.dart';
import 'package:field_app/sync/outbox_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_sync_api.dart';
import '../support/test_env.dart';

void main() {
  late TestEnv env;
  late FakeServer server;
  late OutboxDrainer drainer;

  OutboxDrainer buildDrainer() => OutboxDrainer(
    store: OutboxStore(db: env.db),
    api: server,
    clock: env.clock,
    random: seededRandom(),
  );

  setUp(() {
    env = TestEnv.create();
    server = FakeServer();
    drainer = buildDrainer();
  });
  tearDown(() => env.dispose());

  Future<FieldForm> readForm(String id) => (env.db.select(
    env.db.fieldForms,
  )..where((t) => t.id.equals(id))).getSingle();

  test('empty queue ends immediately', () async {
    final DrainSummary s = await drainer.drain();
    expect(s.stop, DrainStop.queueEmpty);
    expect(server.pushLog, isEmpty);
  });

  test(
    'timeout then success: sent twice, applied once, cleared once (c1)',
    () async {
      final String fid = await env.forms.createForm(
        name: 'S',
        definitionJson: '{}',
      );
      final String oid = (await env.outbox()).single.opId;
      server.script.add(const FakeStep.timeoutBeforeApply());
      final DrainSummary first = await drainer.drain();
      expect(first.stop, DrainStop.retryableFailure);
      env.clock.advance(const Duration(minutes: 1));
      final DrainSummary second = await drainer.drain();
      expect(second.acked, 1);
      expect(await env.outbox(), isEmpty);
      expect(server.pushCountFor(oid), 2);
      expect(server.appliedCount, 1);
      expect((await readForm(fid)).serverVersion, 1);
    },
  );

  test('idempotent retry: lost response, server applies once (c2)', () async {
    final String fid = await env.forms.createForm(
      name: 'S',
      definitionJson: '{}',
    );
    final String oid = (await env.outbox()).single.opId;
    server.script.add(const FakeStep.timeoutAfterApply());
    await drainer.drain();
    expect(server.appliedCount, 1);
    env.clock.advance(const Duration(minutes: 1));
    final DrainSummary s = await drainer.drain();
    expect(s.acked, 1);
    expect(server.appliedCount, 1);
    expect(server.pushCountFor(oid), 2);
    expect((await readForm(fid)).serverVersion, 1);
  });

  test('poison 4xx dead-letters, later ops drain (c3)', () async {
    final String fA = await env.forms.createForm(
      name: 'A',
      definitionJson: '{}',
    );
    final String fB = await env.forms.createForm(
      name: 'B',
      definitionJson: '{}',
    );
    final String poisonId = (await env.outbox()).first.opId;
    server.script.add(const FakeStep.reject(422, reason: 'bad'));
    final DrainSummary s = await drainer.drain();
    expect(s.deadLettered, 1);
    expect(s.acked, 1);
    final List<OutboxOp> left = await env.outbox();
    expect(left, hasLength(1));
    expect(left.single.opId, poisonId);
    expect(left.single.status, OutboxStatus.dead);
    expect((await readForm(fA)).serverVersion, isNull);
    expect((await readForm(fB)).serverVersion, 1);
  });

  test('5xx retries forever, never dead-letters', () async {
    await env.forms.createForm(name: 'S', definitionJson: '{}');
    for (int i = 0; i < 5; i++) {
      server.script.add(const FakeStep.retryLater(503));
      final DrainSummary s = await drainer.drain();
      expect(s.stop, DrainStop.retryableFailure);
      expect((await env.outbox()).single.status, OutboxStatus.pending);
      env.clock.advance(const Duration(minutes: 10));
    }
    final DrainSummary done = await drainer.drain();
    expect(done.acked, 1);
  });

  test('concurrent triggers coalesce to one loop (c5)', () async {
    await env.forms.createForm(name: 'F0', definitionJson: '{}');
    await env.forms.createForm(name: 'F1', definitionJson: '{}');
    await env.forms.createForm(name: 'F2', definitionJson: '{}');
    final Completer<void> gate = Completer<void>();
    server.gate = gate;
    final List<Future<DrainSummary>> calls = <Future<DrainSummary>>[
      for (int i = 0; i < 5; i++) drainer.drain(),
    ];
    await pumpUntil(() => server.pushLog.isNotEmpty);
    gate.complete();
    await Future.wait(calls);
    expect(drainer.loopsStarted, 1);
    expect(server.maxConcurrent, 1);
    expect(server.pushLog, hasLength(3));
    expect(await env.outbox(), isEmpty);
  });

  test('crash recovery resets inflight and re-drains once (c9)', () async {
    final String fid = await env.forms.createForm(
      name: 'S',
      definitionJson: '{}',
    );
    server.script.add(const FakeStep.hangAfterApply());
    unawaited(drainer.drain());
    await pumpUntil(() => server.appliedCount == 1);
    expect((await env.outbox()).single.status, OutboxStatus.inflight);
    final OutboxDrainer restarted = buildDrainer();
    expect(await restarted.recoverAfterCrash(), 1);
    final DrainSummary s = await restarted.drain();
    expect(s.acked, 1);
    expect(await env.outbox(), isEmpty);
    expect((await readForm(fid)).serverVersion, 1);
  });
}
