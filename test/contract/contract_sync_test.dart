import 'dart:async';

import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/remote/sync_api.dart';
import 'package:field_app/sync/outbox_drainer.dart';
import 'package:field_app/sync/outbox_retry.dart';
import 'package:field_app/sync/outbox_store.dart';
import 'package:field_app/sync/sync_coordinator.dart';
import 'package:field_app/sync/triggers/outbox_signals.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/contract_helpers.dart';
import '../support/fake_pull_api.dart';
import '../support/fake_sync_api.dart';
import '../support/fake_triggers.dart';
import '../support/test_env.dart';

void main() {
  late TestEnv env;
  late FakeServer server;

  setUp(() {
    env = TestEnv.create();
    server = FakeServer();
  });
  tearDown(() => env.dispose());

  OutboxDrainer drainer() {
    return OutboxDrainer(
      store: OutboxStore(db: env.db),
      api: server,
      clock: env.clock,
      random: seededRandom(),
    );
  }

  Future<FieldForm> form(String id) {
    return (env.db.select(
      env.db.fieldForms,
    )..where((t) => t.id.equals(id))).getSingle();
  }

  Future<String> newForm(String name) {
    return env.forms.createForm(name: name, definitionJson: '{}');
  }

  // ---------------------------------------------------------- contract 1
  group('CONTRACT 1: timeout then success', () {
    test('CONTRACT 1: a timeout before apply, then success, clears the '
        'outbox exactly once with no extra sends', () async {
      await auditOutboxDeletes(env.db);
      final String formId = await newForm('Survey');
      final OutboxOp op = (await env.outbox()).single;
      final OutboxDrainer d = drainer();
      server.script.add(const FakeStep.timeoutBeforeApply());

      await d.drain();
      expect(await auditedDeletes(env.db), isEmpty);
      expect(server.appliedCount, 0);
      env.clock.advance(const Duration(minutes: 1));
      await d.drain();
      await d.drain();
      await d.drain();

      expect(server.pushCountFor(op.opId), 2);
      expect(server.pushLog, hasLength(2));
      expect(server.appliedCount, 1);
      expect(await auditedDeletes(env.db), <int>[op.seq]);
      expect((await form(formId)).serverVersion, 1);
      expect(await env.outbox(), isEmpty);
    });

    test('CONTRACT 1: a response lost after apply still clears the outbox '
        'exactly once and applies nothing twice', () async {
      await auditOutboxDeletes(env.db);
      final String formId = await newForm('Survey');
      final OutboxOp op = (await env.outbox()).single;
      final OutboxDrainer d = drainer();
      server.script.add(const FakeStep.timeoutAfterApply());

      await d.drain();
      expect(server.appliedCount, 1);
      expect(await auditedDeletes(env.db), isEmpty);
      env.clock.advance(const Duration(minutes: 1));
      await d.drain();
      await d.drain();

      expect(server.pushCountFor(op.opId), 2);
      expect(server.appliedCount, 1);
      expect(await auditedDeletes(env.db), <int>[op.seq]);
      expect((await form(formId)).serverVersion, 1);
    });
  });

  // ---------------------------------------------------------- contract 2
  group('CONTRACT 2: idempotent retry', () {
    test('CONTRACT 2: a lost response resends the same opId; the server '
        'applies once and the client stores once', () async {
      final String formId = await newForm('Survey');
      server.script.add(const FakeStep.timeoutAfterApply());
      final OutboxOp op = (await env.outbox()).single;
      final OutboxDrainer d = drainer();

      await d.drain();
      env.clock.advance(const Duration(minutes: 1));
      await d.drain();

      expect(server.pushCountFor(op.opId), 2);
      expect(server.appliedCount, 1);
      expect((await form(formId)).serverVersion, 1);
      expect(await env.outbox(), isEmpty);
    });

    test('CONTRACT 2: a duplicate acknowledgement is rejected and changes '
        'nothing', () async {
      final String formId = await newForm('Survey');
      final OutboxOp op = (await env.outbox()).single;
      final OutboxStore store = OutboxStore(db: env.db);
      final PushAck ack = PushAck(serverVersion: 4, serverTs: serverTime(9));

      await store.applyAck(op, ack);
      await expectLater(store.applyAck(op, ack), throwsStateError);

      final FieldForm row = await form(formId);
      expect(row.serverVersion, 4);
      expect(row.serverUpdatedAt, serverTime(9));
      expect(await env.outbox(), isEmpty);
    });
  });

  // ---------------------------------------------------------- contract 3
  group('CONTRACT 3: poison ops', () {
    test('CONTRACT 3: a 4xx op is dead-lettered with its reason and later '
        'ops still drain', () async {
      final String a = await newForm('A');
      final String b = await newForm('B');
      final String c = await newForm('C');
      final String poisonOpId = (await env.outbox()).first.opId;
      server.script.add(const FakeStep.reject(422, reason: 'bad shape'));
      final OutboxDrainer d = drainer();

      final DrainSummary summary = await d.drain();
      await d.drain();

      expect(summary.deadLettered, 1);
      expect(summary.acked, 2);
      final List<OutboxOp> left = await env.outbox();
      expect(left, hasLength(1));
      expect(left.single.status, OutboxStatus.dead);
      expect(server.pushCountFor(poisonOpId), 1);
      expect((await form(a)).serverVersion, isNull);
      expect((await form(b)).serverVersion, 1);
      expect((await form(c)).serverVersion, 1);
    });

    test('CONTRACT 3: every permanent 4xx dead-letters; 408, 429 and 5xx '
        'never do', () async {
      Future<OutboxStatus> statusAfter(FakeStep step) async {
        final TestEnv e = TestEnv.create();
        try {
          final FakeServer s = FakeServer();
          await e.forms.createForm(name: 'F', definitionJson: '{}');
          s.script.add(step);
          await OutboxDrainer(
            store: OutboxStore(db: e.db),
            api: s,
            clock: e.clock,
            random: seededRandom(),
          ).drain();
          return (await e.outbox()).single.status;
        } finally {
          await e.dispose();
        }
      }

      for (final int code in <int>[400, 401, 403, 404, 409, 410, 413, 422]) {
        expect(
          await statusAfter(FakeStep.reject(code)),
          OutboxStatus.dead,
          reason: 'HTTP $code',
        );
      }
      for (final int code in <int>[408, 429, 500, 502, 503, 504]) {
        expect(
          await statusAfter(FakeStep.retryLater(code)),
          OutboxStatus.pending,
          reason: 'HTTP $code',
        );
      }
    });

    test('CONTRACT 3: a dead op is never retried automatically, but the '
        'user can retry it', () async {
      final String formId = await newForm('Survey');
      server.script.add(const FakeStep.reject(422, reason: 'bad'));
      final OutboxDrainer d = drainer();
      await d.drain();
      env.clock.advance(const Duration(days: 1));
      await d.drain();
      expect(server.pushLog, hasLength(1));

      await OutboxRetry(db: env.db).retryEntity(EntityType.fieldForm, formId);
      await d.drain();

      expect(server.pushLog, hasLength(2));
      expect(await env.outbox(), isEmpty);
    });
  });

  // ---------------------------------------------------------- contract 5
  group('CONTRACT 5: concurrent triggers', () {
    test('CONTRACT 5: twenty simultaneous drains share one loop and send '
        'every op once', () async {
      for (int i = 0; i < 6; i++) {
        await newForm('F$i');
      }
      final OutboxDrainer d = drainer();
      final Completer<void> gate = Completer<void>();
      server.gate = gate;

      final List<Future<DrainSummary>> calls = <Future<DrainSummary>>[
        for (int i = 0; i < 20; i++) d.drain(),
      ];
      await pumpUntil(() => server.pushLog.isNotEmpty);
      gate.complete();
      await Future.wait(calls);

      expect(d.loopsStarted, 1);
      expect(server.maxConcurrent, 1);
      expect(server.pushLog.toSet(), hasLength(server.pushLog.length));
      expect(server.appliedCount, 6);
      expect(await env.outbox(), isEmpty);
    });

    test('CONTRACT 5: a storm of triggers from every source never overlaps '
        'sends and never repeats an op', () async {
      for (int i = 0; i < 5; i++) {
        await newForm('F$i');
      }
      final FakeConnectivity connectivity = FakeConnectivity();
      final StreamController<void> signals = StreamController<void>.broadcast();
      final ManualScheduler scheduler = ManualScheduler(env.clock);
      final SyncCoordinator coordinator = SyncCoordinator(
        drainer: drainer(),
        connectivity: connectivity,
        probe: FakeProbe(),
        scheduler: scheduler,
        clock: env.clock,
        random: seededRandom(3),
        hasPendingWork: () => outboxHasPendingWork(env.db),
        writeSignals: signals.stream,
      );
      final Completer<void> gate = Completer<void>();
      server.gate = gate;
      try {
        await coordinator.start();
        await pumpUntil(() => server.pushLog.isNotEmpty);

        for (int i = 0; i < 5; i++) {
          connectivity.emit(true);
          unawaited(coordinator.requestSync(SyncReason.resume));
          signals.add(null);
        }
        await pumpEventQueue();
        await scheduler.advance(const Duration(seconds: 3));
        gate.complete();
        await coordinator.settled();

        expect(server.maxConcurrent, 1);
        expect(server.pushLog.toSet(), hasLength(server.pushLog.length));
        expect(server.appliedCount, 5);
        expect(await env.outbox(), isEmpty);
      } finally {
        await coordinator.dispose();
        await connectivity.close();
        await signals.close();
      }
    });
  });

  // ---------------------------------------------------------- contract 9
  group('CONTRACT 9: crash recovery', () {
    test('CONTRACT 9: after a kill mid-send, a restart recovers the '
        'inflight op and everything drains exactly once, in order', () async {
      await newForm('One');
      await newForm('Two');
      await newForm('Three');
      final List<OutboxOp> ops = await env.outbox();
      server.script
        ..add(const FakeStep.ok())
        ..add(const FakeStep.hangAfterApply());

      unawaited(drainer().drain());
      await pumpUntil(() => server.appliedCount == 2);
      final List<OutboxOp> mid = await env.outbox();
      expect(mid.map((OutboxOp o) => o.status).toList(), <OutboxStatus>[
        OutboxStatus.inflight,
        OutboxStatus.pending,
      ]);

      final FakeConnectivity connectivity = FakeConnectivity();
      final StreamController<void> signals = StreamController<void>.broadcast();
      final SyncCoordinator coordinator = SyncCoordinator(
        drainer: drainer(),
        connectivity: connectivity,
        probe: FakeProbe(),
        scheduler: ManualScheduler(env.clock),
        clock: env.clock,
        random: seededRandom(3),
        hasPendingWork: () => outboxHasPendingWork(env.db),
        writeSignals: signals.stream,
      );
      try {
        await coordinator.start();
        await coordinator.settled();

        expect(await env.outbox(), isEmpty);
        expect(server.appliedCount, 3);
        expect(server.pushLog, <String>[
          ops[0].opId,
          ops[1].opId,
          ops[1].opId,
          ops[2].opId,
        ]);
      } finally {
        await coordinator.dispose();
        await connectivity.close();
        await signals.close();
      }
    });
  });
}
