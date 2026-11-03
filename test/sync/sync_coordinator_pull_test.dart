import 'dart:async';

import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/sync/outbox_drainer.dart';
import 'package:field_app/sync/outbox_store.dart';
import 'package:field_app/sync/pull_worker.dart';
import 'package:field_app/sync/remote_applier.dart';
import 'package:field_app/sync/sync_coordinator.dart';
import 'package:field_app/sync/triggers/outbox_signals.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:field_app/data/remote/pull_api.dart';

import '../support/fake_pull_api.dart';
import '../support/fake_sync_api.dart';
import '../support/fake_triggers.dart';
import '../support/fakes.dart';
import '../support/test_env.dart';

void main() {
  late TestEnv env;
  late FakeServer server;
  late FakeProbe probe;
  late FakePullApi pullApi;
  late FakeConnectivity connectivity;
  late StreamController<void> signals;
  late SyncCoordinator coordinator;

  setUp(() {
    env = TestEnv.create();
    server = FakeServer();
    probe = FakeProbe();
    pullApi = FakePullApi();
    connectivity = FakeConnectivity();
    signals = StreamController<void>.broadcast();
    final PullWorker worker = PullWorker(
      db: env.db,
      api: pullApi,
      applier: RemoteApplier(
        db: env.db,
        ids: SequentialIdGenerator(prefix: 'c'),
      ),
    );
    coordinator = SyncCoordinator(
      drainer: OutboxDrainer(
        store: OutboxStore(db: env.db),
        api: server,
        clock: env.clock,
        random: seededRandom(),
      ),
      connectivity: connectivity,
      probe: probe,
      scheduler: ManualScheduler(env.clock),
      clock: env.clock,
      random: seededRandom(3),
      hasPendingWork: () => outboxHasPendingWork(env.db),
      writeSignals: signals.stream,
      pull: () async {
        await worker.pull();
      },
    );
  });

  tearDown(() async {
    await coordinator.dispose();
    await connectivity.close();
    await signals.close();
    await env.dispose();
  });

  Future<List<FieldForm>> forms() => env.db.select(env.db.fieldForms).get();

  test('after draining, the coordinator pulls remote changes', () async {
    pullApi.pages.add(
      pullPage(<RemoteChange>[
        remoteForm(
          id: 'form-9',
          version: 1,
          ts: 1,
          op: OutboxOpType.create,
          fields: {'name': 'From elsewhere'},
        ),
      ], next: 'c1'),
    );
    await coordinator.requestSync(SyncReason.manual);
    final rows = await forms();
    expect(rows.map((f) => f.name), ['From elsewhere']);
    expect(pullApi.cursorsSeen, hasLength(1));
  });

  test('nothing is pulled while the server is unreachable', () async {
    probe.reachable = false;
    await coordinator.requestSync(SyncReason.manual);
    expect(pullApi.cursorsSeen, isEmpty);
    expect(await forms(), isEmpty);
  });

  test('a failing pull does not stop the local drain', () async {
    await env.forms.createForm(name: 'Local', definitionJson: '{}');
    pullApi.failure = Exception('boom');
    await coordinator.requestSync(SyncReason.manual);
    expect(await env.outbox(), isEmpty);
    expect(server.appliedCount, 1);
    expect(pullApi.cursorsSeen, hasLength(1));
  });
}
