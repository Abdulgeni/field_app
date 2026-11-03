import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/remote/sync_api.dart';
import 'package:field_app/domain/form_definition.dart';
import 'package:field_app/domain/merge.dart';
import 'package:field_app/sync/outbox_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_pull_api.dart';
import '../support/fakes.dart';
import '../support/test_env.dart';

void main() {
  late TestEnv env;
  late OutboxStore store;
  late String recordId;

  setUp(() async {
    env = TestEnv.create();
    store = OutboxStore(
      db: env.db,
      ids: SequentialIdGenerator(prefix: 'rv'),
    );
    final formId = await env.forms.createForm(
      name: 'Survey',
      definitionJson: '{}',
    );
    recordId = await env.records.createRecord(
      formId: formId,
      fields: {'name': 'Ann', 'notes': 'n1'},
    );
    final ops = await env.outbox();
    await store.applyAck(
      ops[0],
      PushAck(serverVersion: 1, serverTs: serverTime(1)),
    );
    await store.applyAck(
      ops[1],
      PushAck(serverVersion: 1, serverTs: serverTime(2)),
    );
  });
  tearDown(() => env.dispose());

  Future<FieldRecord> record() => (env.db.select(
    env.db.fieldRecords,
  )..where((t) => t.id.equals(recordId))).getSingle();

  FieldConflict conflict(String field, String value, int ts) => FieldConflict(
    fieldName: field,
    remoteValue: value,
    remoteServerTs: serverTime(ts),
    remoteDeviceId: 'dev-2',
    remoteUserId: 'user-2',
  );

  Future<OutboxOp> editBoth(String name, String notes) async {
    await env.records.updateRecord(recordId, {'name': name, 'notes': notes});
    return (await env.outbox()).last;
  }

  test(
    'ack with a conflict creates a review item and shows server value',
    () async {
      final op = await editBoth('Mine', 'n2');
      await store.applyAck(
        op,
        PushAck(
          serverVersion: 2,
          serverTs: serverTime(10),
          conflicts: [conflict('name', 'Theirs', 7)],
        ),
      );
      final r = await record();
      final d = decodeRecordData(r.dataJson);
      final s = decodeFieldStamps(r.fieldServerTimestampsJson);
      expect(d['name'], 'Theirs');
      expect(d['notes'], 'n2');
      expect(s['notes'], serverMs(10));
      expect(s['name'], serverMs(7));
      expect(r.serverVersion, 2);
      expect(await env.outbox(), isEmpty);
      final items = await env.db.select(env.db.manualReviewItems).get();
      expect(items, hasLength(1));
      expect(items.single.fieldName, 'name');
      expect(items.single.localValue, '"Mine"');
      expect(items.single.remoteValue, '"Theirs"');
    },
  );

  test('ack without conflicts stamps all sent fields', () async {
    final op = await editBoth('Bo', 'n3');
    await store.applyAck(
      op,
      PushAck(serverVersion: 2, serverTs: serverTime(9)),
    );
    final r = await record();
    final s = decodeFieldStamps(r.fieldServerTimestampsJson);
    expect(s['name'], serverMs(9));
    expect(s['notes'], serverMs(9));
    expect(await env.db.select(env.db.manualReviewItems).get(), isEmpty);
  });

  test('a failed review insert rolls the whole ack back', () async {
    final op = await editBoth('Mine', 'n2');
    await env.db.customStatement(
      "CREATE TRIGGER block_review BEFORE INSERT ON manual_review_items "
      "BEGIN SELECT RAISE(ABORT, 'forced'); END;",
    );
    await expectLater(
      store.applyAck(
        op,
        PushAck(
          serverVersion: 2,
          serverTs: serverTime(10),
          conflicts: [conflict('name', 'Theirs', 7)],
        ),
      ),
      throwsA(anything),
    );
    expect(await env.outbox(), hasLength(1));
    expect((await record()).serverVersion, 1);
  });
}
