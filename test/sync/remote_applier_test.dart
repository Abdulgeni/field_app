import 'dart:convert';

import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/repositories/repository_exceptions.dart';
import 'package:field_app/domain/form_definition.dart';
import 'package:field_app/domain/merge.dart';
import 'package:field_app/sync/remote_applier.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_pull_api.dart';
import '../support/fakes.dart';
import '../support/test_env.dart';

void main() {
  late TestEnv env;
  late RemoteApplier applier;

  setUp(() {
    env = TestEnv.create();
    applier = RemoteApplier(
      db: env.db,
      ids: SequentialIdGenerator(prefix: 'c'),
    );
  });
  tearDown(() => env.dispose());

  Future<void> seed() async {
    await applier.apply(
      remoteForm(
        id: 'form-1',
        version: 1,
        ts: 1,
        op: OutboxOpType.create,
        fields: <String, Object?>{
          'name': 'Survey',
          'definition': <String, Object?>{'fields': <Object?>[]},
        },
      ),
    );
    await applier.apply(
      remoteRecord(
        id: 'rec-1',
        version: 1,
        ts: 2,
        op: OutboxOpType.create,
        formId: 'form-1',
        fields: <String, Object?>{'field_1': 'base', 'field_2': 'other'},
      ),
    );
  }

  Future<FieldRecord> record() => (env.db.select(
    env.db.fieldRecords,
  )..where((t) => t.id.equals('rec-1'))).getSingle();

  Map<String, Object?> data(FieldRecord r) => decodeRecordData(r.dataJson);
  Future<List<ManualReviewItem>> reviews() =>
      env.db.select(env.db.manualReviewItems).get();
  Future<List<ConflictHistory>> history() =>
      env.db.select(env.db.conflictHistories).get();

  test(
    'remote creates insert the form and record with per-field timestamps',
    () async {
      await seed();
      final r = await record();
      expect(data(r), {'field_1': 'base', 'field_2': 'other'});
      expect(r.serverVersion, 1);
      expect(decodeFieldStamps(r.fieldServerTimestampsJson), {
        'field_1': serverMs(2),
        'field_2': serverMs(2),
      });
      expect(await env.outbox(), isEmpty);
    },
  );

  test(
    'a record whose form is unknown is missingParent and writes nothing',
    () async {
      final result = await applier.apply(
        remoteRecord(
          id: 'rec-1',
          version: 1,
          ts: 2,
          op: OutboxOpType.create,
          formId: 'nope',
          fields: {'field_1': 'x'},
        ),
      );
      expect(result, ApplyResult.missingParent);
      expect(await env.db.select(env.db.fieldRecords).get(), isEmpty);
    },
  );

  test('applying the same change twice changes nothing', () async {
    await seed();
    final edit = remoteRecord(
      id: 'rec-1',
      version: 2,
      ts: 3,
      fields: {'field_1': 'v2'},
    );
    expect(await applier.apply(edit), ApplyResult.applied);
    expect(await applier.apply(edit), ApplyResult.ignored);
    expect(data(await record())['field_1'], 'v2');
    expect(await history(), isEmpty);
  });

  test(
    'field-level merge: remote edit of another field keeps local edit',
    () async {
      await seed();
      await env.records.updateRecord('rec-1', {'field_1': 'mine'});
      await applier.apply(
        remoteRecord(
          id: 'rec-1',
          version: 3,
          ts: 3,
          fields: {'field_2': 'remote2'},
        ),
      );
      final r = await record();
      expect(data(r), {'field_1': 'mine', 'field_2': 'remote2'});
      expect(await reviews(), isEmpty);
      final ops = await env.outbox();
      expect(ops, hasLength(1));
      expect(ops.single.payload, '{"fields":{"field_1":"mine"}}');
      expect(ops.single.baseServerVersion, 3);
    },
  );

  test('same-field collision goes to review with full provenance', () async {
    await seed();
    await env.records.updateRecord('rec-1', {'field_1': 'mine'});
    await applier.apply(
      remoteRecord(
        id: 'rec-1',
        version: 3,
        ts: 3,
        fields: {'field_1': 'theirs'},
      ),
    );
    final items = await reviews();
    expect(items, hasLength(1));
    expect(items.single.localValue, '"mine"');
    expect(items.single.remoteValue, '"theirs"');
    expect(items.single.localDeviceId, 'dev-1');
    expect(items.single.remoteDeviceId, 'dev-remote');
    expect(data(await record())['field_1'], 'theirs');
    expect(await env.outbox(), isEmpty);
  });

  test('older remote value loses and its text is preserved forever', () async {
    await seed();
    await applier.apply(
      remoteRecord(id: 'rec-1', version: 2, ts: 10, fields: {'field_1': 'new'}),
    );
    await applier.apply(
      remoteRecord(
        id: 'rec-1',
        version: 3,
        ts: 5,
        fields: {'field_1': 'old text'},
      ),
    );
    expect(data(await record())['field_1'], 'new');
    final rows = await history();
    expect(rows, hasLength(1));
    expect(jsonDecode(rows.single.losingValue), 'old text');
    expect(rows.single.outcome, ConflictOutcome.lostByServerTimestamp);
  });

  test('remote delete tombstones, drops pending edit, keeps text', () async {
    await seed();
    await env.records.updateRecord('rec-1', {'field_1': 'my unsynced'});
    await applier.apply(
      remoteRecord(id: 'rec-1', version: 3, ts: 3, op: OutboxOpType.delete),
    );
    final r = await record();
    expect(r.deletedAt, serverTime(3));
    expect(await env.outbox(), isEmpty);
    final rows = await history();
    expect(rows, hasLength(1));
    expect(rows.single.outcome, ConflictOutcome.lostToDelete);
    await expectLater(
      env.records.updateRecord('rec-1', {'field_1': 'again'}),
      throwsA(isA<EntityDeletedException>()),
    );
  });

  test('stale remote edit never resurrects a deleted record', () async {
    await seed();
    await applier.apply(
      remoteRecord(id: 'rec-1', version: 4, ts: 5, op: OutboxOpType.delete),
    );
    await applier.apply(
      remoteRecord(
        id: 'rec-1',
        version: 5,
        ts: 3,
        fields: {'field_1': 'ghost'},
      ),
    );
    final r = await record();
    expect(r.deletedAt, serverTime(5));
    expect(data(r)['field_1'], 'base');
    final rows = await history();
    expect(rows, hasLength(1));
    expect(rows.single.outcome, ConflictOutcome.lostToDelete);
  });

  test(
    'pending ops are rebased onto the newest applied server version',
    () async {
      await seed();
      await env.records.updateRecord('rec-1', {'field_2': 'x'});
      expect((await env.outbox()).single.baseServerVersion, 1);
      await applier.apply(
        remoteRecord(id: 'rec-1', version: 5, ts: 9, fields: {'field_1': 'y'}),
      );
      expect((await env.outbox()).single.baseServerVersion, 5);
    },
  );

  test('forms: remote update applies; remote delete tombstones', () async {
    await seed();
    await applier.apply(
      remoteForm(id: 'form-1', version: 2, ts: 3, fields: {'name': 'Renamed'}),
    );
    final form = await (env.db.select(
      env.db.fieldForms,
    )..where((t) => t.id.equals('form-1'))).getSingle();
    expect(form.name, 'Renamed');
    await applier.apply(
      remoteForm(id: 'form-1', version: 3, ts: 4, op: OutboxOpType.delete),
    );
    final deleted = await (env.db.select(
      env.db.fieldForms,
    )..where((t) => t.id.equals('form-1'))).getSingle();
    expect(deleted.deletedAt, serverTime(4));
  });
}
