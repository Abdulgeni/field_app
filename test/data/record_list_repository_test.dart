import 'dart:async';

import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/repositories/record_list_repository.dart';
import 'package:field_app/domain/record_sync_status.dart';
import 'package:field_app/sync/outbox_drainer.dart';
import 'package:field_app/sync/outbox_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_sync_api.dart';
import '../support/test_env.dart';

void main() {
  late TestEnv env;
  late FakeServer server;
  late OutboxDrainer drainer;
  late RecordListRepository repo;

  setUp(() {
    env = TestEnv.create();
    server = FakeServer();
    drainer = OutboxDrainer(
      store: OutboxStore(db: env.db),
      api: server,
      clock: env.clock,
      random: seededRandom(),
    );
    repo = RecordListRepository(db: env.db);
  });
  tearDown(() => env.dispose());

  Future<String> newForm([String name = 'Survey']) =>
      env.forms.createForm(name: name, definitionJson: '{}');

  Future<String> newRecord(String formId, [String name = 'Ann']) => env.records
      .createRecord(formId: formId, fields: <String, Object?>{'name': name});

  Future<List<RecordListItem>> items(String formId) =>
      repo.watchItems(formId).first;

  test('an unsynced record is pending', () async {
    final String formId = await newForm();
    final String id = await newRecord(formId);
    final List<RecordListItem> list = await items(formId);
    expect(list, hasLength(1));
    expect(list.single.record.id, id);
    expect(list.single.sync.status, SyncStatus.pending);
  });

  test('after drain ack, the record is synced', () async {
    final String formId = await newForm();
    await newRecord(formId);
    await drainer.drain();
    final List<RecordListItem> list = await items(formId);
    expect(list.single.sync.status, SyncStatus.synced);
    expect(list.single.record.serverVersion, 1);
  });

  test('dead-lettered create → failed with reason', () async {
    final String formId = await newForm();
    await newRecord(formId);
    server.script
      ..add(const FakeStep.ok())
      ..add(const FakeStep.reject(422, reason: 'bad shape'));
    await drainer.drain();
    final List<RecordListItem> list = await items(formId);
    expect(list.single.sync.status, SyncStatus.failed);
    expect(list.single.sync.reason, 'HTTP 422: bad shape');
  });

  test('inflight op → syncing', () async {
    final String formId = await newForm();
    await newRecord(formId);
    final OutboxOp op = (await env.outbox()).last;
    await OutboxStore(db: env.db).markInflight(op);
    final List<RecordListItem> list = await items(formId);
    expect(list.single.sync.status, SyncStatus.syncing);
  });

  test('multiple outbox rows for one record produce one item', () async {
    final String formId = await newForm();
    final String id = await newRecord(formId);
    await env.records.updateRecord(id, <String, Object?>{'name': 'Bo'});
    final List<RecordListItem> list = await items(formId);
    expect(list, hasLength(1));
    expect(list.single.sync.status, SyncStatus.pending);
  });

  test('dead create beats pending update', () async {
    final String formId = await newForm();
    final String id = await newRecord(formId);
    await env.records.updateRecord(id, <String, Object?>{'name': 'Bo'});
    server.script
      ..add(const FakeStep.ok())
      ..add(const FakeStep.reject(422, reason: 'bad'))
      ..add(const FakeStep.retryLater(503));
    await drainer.drain();
    final List<RecordListItem> list = await items(formId);
    expect(list.single.sync.status, SyncStatus.failed);
    expect(list.single.sync.reason, 'HTTP 422: bad');
  });

  test('deleted records and other forms are not listed', () async {
    final String a = await newForm('A');
    final String b = await newForm('B');
    final String keep = await newRecord(a, 'keep');
    final String gone = await newRecord(a, 'gone');
    await newRecord(b, 'other');
    await env.records.deleteRecord(gone);
    final List<RecordListItem> list = await items(a);
    expect(list.map((i) => i.record.id), [keep]);
  });

  test('records ordered by last change, newest first', () async {
    final String formId = await newForm();
    final String first = await newRecord(formId, 'first');
    env.clock.advance(const Duration(minutes: 1));
    final String second = await newRecord(formId, 'second');
    final List<RecordListItem> list = await items(formId);
    expect(list.map((i) => i.record.id), [second, first]);
  });

  test('stream emits new status after drain', () async {
    final String formId = await newForm();
    await newRecord(formId);
    final List<SyncStatus> statuses = <SyncStatus>[];
    final StreamSubscription<List<RecordListItem>> sub = repo
        .watchItems(formId)
        .listen((List<RecordListItem> list) {
          if (list.isNotEmpty) statuses.add(list.single.sync.status);
        });
    await pumpEventQueue();
    await drainer.drain();
    await pumpEventQueue();
    await sub.cancel();
    expect(statuses.first, SyncStatus.pending);
    expect(statuses.last, SyncStatus.synced);
  });
}
