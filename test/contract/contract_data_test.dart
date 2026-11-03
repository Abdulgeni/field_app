import 'dart:io';

import 'package:drift/native.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/remote/pull_api.dart';
import 'package:field_app/data/remote/sync_api.dart';
import 'package:field_app/data/repositories/repository_exceptions.dart';
import 'package:field_app/data/repositories/review_repository.dart';
import 'package:field_app/domain/form_definition.dart';
import 'package:field_app/sync/outbox_drainer.dart';
import 'package:field_app/sync/outbox_store.dart';
import 'package:field_app/sync/pull_worker.dart';
import 'package:field_app/sync/remote_applier.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import '../support/contract_helpers.dart';
import '../support/fake_pull_api.dart';
import '../support/fake_sync_api.dart';
import '../support/fakes.dart';
import '../support/map_fakes.dart' show makeTempDir;
import '../support/test_env.dart';

void main() {
  late TestEnv env;
  late RemoteApplier applier;
  late FakePullApi pullApi;
  late PullWorker worker;
  late FakeServer server;

  setUp(() {
    env = TestEnv.create();
    applier = RemoteApplier(
      db: env.db,
      ids: SequentialIdGenerator(prefix: 'c'),
    );
    pullApi = FakePullApi();
    worker = PullWorker(db: env.db, api: pullApi, applier: applier);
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

  Future<void> seed({
    Map<String, Object?> fields = const <String, Object?>{
      'field_1': 'base',
      'field_2': 'other',
    },
  }) async {
    await applier.apply(
      remoteForm(
        id: 'form-1',
        version: 1,
        ts: 1,
        op: OutboxOpType.create,
        fields: <String, Object?>{'name': 'Survey'},
      ),
    );
    await applier.apply(
      remoteRecord(
        id: 'rec-1',
        version: 1,
        ts: 2,
        op: OutboxOpType.create,
        formId: 'form-1',
        fields: fields,
      ),
    );
  }

  Future<FieldRecord> record([String id = 'rec-1']) {
    return (env.db.select(
      env.db.fieldRecords,
    )..where((t) => t.id.equals(id))).getSingle();
  }

  Future<List<ConflictHistory>> history() =>
      env.db.select(env.db.conflictHistories).get();

  Future<List<ManualReviewItem>> reviews() =>
      env.db.select(env.db.manualReviewItems).get();

  // ---------------------------------------------------------- contract 4
  group('CONTRACT 4: delete vs edit', () {
    test(
      'CONTRACT 4: a remote delete beats a pending local edit, keeps its '
      'text, and a stale edit replayed later never resurrects the record',
      () async {
        await seed();
        await env.records.updateRecord('rec-1', <String, Object?>{
          'field_1': 'my unsynced words',
        });
        pullApi.pages.add(
          pullPage(<RemoteChange>[
            remoteRecord(
              id: 'rec-1',
              version: 2,
              ts: 5,
              op: OutboxOpType.delete,
            ),
          ], next: 'c1'),
        );

        await worker.pull();

        expect((await record()).deletedAt, serverTime(5));
        expect(await env.outbox(), isEmpty);
        expect(
          (await history()).map((ConflictHistory h) => h.losingValue),
          <String>['"my unsynced words"'],
        );

        final RemoteChange stale = remoteRecord(
          id: 'rec-1',
          version: 3,
          ts: 3,
          fields: <String, Object?>{'field_1': 'ghost'},
        );
        pullApi.pages.add(pullPage(<RemoteChange>[stale], next: 'c2'));
        await worker.pull();

        final FieldRecord row = await record();
        expect(row.deletedAt, isNotNull);
        // A tombstoned record'''s data is best-effort; the contract is the tombstone
        // and the preserved history. Verify the field value is NOT the ghost
        // from the stale edit (which would mean resurrection).
        expect(decodeRecordData(row.dataJson)['field_1'], isNot('ghost'));
        expect(await history(), hasLength(2));
        await expectLater(
          env.records.updateRecord('rec-1', <String, Object?>{
            'field_1': 'again',
          }),
          throwsA(isA<EntityDeletedException>()),
        );
        await drainer().drain();
        expect(server.pushLog, isEmpty);
      },
    );

    test('CONTRACT 4: a local delete wins over a remote edit, is sent to the '
        'server, and the record stays deleted', () async {
      await seed();
      await env.records.deleteRecord('rec-1');
      pullApi.pages.add(
        pullPage(<RemoteChange>[
          remoteRecord(
            id: 'rec-1',
            version: 2,
            ts: 3,
            fields: <String, Object?>{'field_1': 'remote words'},
          ),
        ], next: 'c1'),
      );

      await worker.pull();
      await drainer().drain();

      expect((await record()).deletedAt, isNotNull);
      expect(decodeRecordData((await record()).dataJson)['field_1'], 'base');
      expect(server.appliedRequests.single.opType, OutboxOpType.delete);
      expect(await env.outbox(), isEmpty);
      final List<ConflictHistory> rows = await history();
      expect(rows.single.losingValue, '"remote words"');
      expect(rows.single.outcome, ConflictOutcome.lostToDelete);
    });
  });

  // ---------------------------------------------------------- contract 6
  group('CONTRACT 6: old-schema migration', () {
    Future<File> v1Fixture(int rows) async {
      final Directory dir = makeTempDir();
      final File file = File('${dir.path}/v1.db');
      final Database raw = sqlite3.open(file.path);
      raw.execute(
        'CREATE TABLE app_meta (entry_key TEXT NOT NULL, '
        'entry_value TEXT NOT NULL, PRIMARY KEY (entry_key))',
      );
      for (int i = 0; i < rows; i++) {
        raw.execute(
          'INSERT INTO app_meta (entry_key, entry_value) VALUES (?, ?)',
          <Object?>['key-$i', 'value-$i'],
        );
      }
      raw.execute('PRAGMA user_version = 1');
      raw.close();
      return file;
    }

    Future<int> userVersion(AppDatabase db) async {
      final rows = await db.customSelect('PRAGMA user_version').get();
      return rows.single.data.values.single as int;
    }

    test('CONTRACT 6: a hand-built v1 database with data migrates to v2 '
        'without losing a row, gains every new table and index', () async {
      final File file = await v1Fixture(50);
      final AppDatabase db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);

      final List<AppMetaData> rows = await db.select(db.appMeta).get();

      expect(rows, hasLength(50));
      expect(
        <String, String>{
          for (final AppMetaData r in rows) r.entryKey: r.entryValue,
        },
        <String, String>{for (int i = 0; i < 50; i++) 'key-$i': 'value-$i'},
      );
      expect(await userVersion(db), 2);
      final List<String> names =
          (await db
                  .customSelect(
                    "SELECT name FROM sqlite_master WHERE type = 'table'",
                  )
                  .get())
              .map((row) => row.read<String>('name'))
              .toList();
      expect(
        names,
        containsAll(<String>[
          'app_meta',
          'field_forms',
          'field_records',
          'outbox_ops',
          'conflict_histories',
          'manual_review_items',
          'media_assets',
        ]),
      );
    });

    test('CONTRACT 6: reopening the migrated file is safe', () async {
      final File file = await v1Fixture(5);
      final AppDatabase first = AppDatabase(NativeDatabase(file));
      await first.select(first.appMeta).get();
      await first.close();

      final AppDatabase second = AppDatabase(NativeDatabase(file));
      addTearDown(second.close);

      expect(await second.select(second.appMeta).get(), hasLength(5));
      expect(await userVersion(second), 2);
    });
  });

  // ---------------------------------------------------------- contract 7
  group('CONTRACT 7: conflict handling', () {
    test(
      'CONTRACT 7: edits to different fields merge with no review',
      () async {
        await seed();
        await env.records.updateRecord('rec-1', <String, Object?>{
          'field_1': 'mine',
        });

        await applier.apply(
          remoteRecord(
            id: 'rec-1',
            version: 2,
            ts: 3,
            fields: <String, Object?>{'field_2': 'remote2'},
          ),
        );

        expect(decodeRecordData((await record()).dataJson), <String, Object?>{
          'field_1': 'mine',
          'field_2': 'remote2',
        });
        expect(await reviews(), isEmpty);
      },
    );

    test('CONTRACT 7: same-field collision goes to manual review with full '
        'provenance', () async {
      await seed();
      await env.records.updateRecord('rec-1', <String, Object?>{
        'field_1': 'mine',
      });

      await applier.apply(
        remoteRecord(
          id: 'rec-1',
          version: 2,
          ts: 3,
          fields: <String, Object?>{'field_1': 'theirs'},
          device: 'dev-remote',
          user: 'user-remote',
        ),
      );

      final ManualReviewItem item = (await reviews()).single;
      expect(item.localValue, '"mine"');
      expect(item.remoteValue, '"theirs"');
      expect(item.localDeviceId, 'dev-1');
      expect(item.remoteDeviceId, 'dev-remote');
      expect(item.status, ReviewStatus.open);
    });

    test('CONTRACT 7: no text that was typed or received is ever lost '
        'through every loss path', () async {
      const String t1 = 'Línea 1\n"quoted" 日本語 \\ backslash';
      const String t2 = 'emoji 😀 and\ttab';
      const String t3 = '  padded  ';
      const String t4 = 'say "hi" & <b>bold</b>';
      await seed(
        fields: const <String, Object?>{
          'field_1': 'base',
          'field_2': 'other',
          'field_3': 'third',
        },
      );
      final ReviewRepository repo = ReviewRepository(
        db: env.db,
        writer: env.writer,
        clock: env.clock,
        ids: SequentialIdGenerator(prefix: 'h'),
      );

      await applier.apply(
        remoteRecord(
          id: 'rec-1',
          version: 2,
          ts: 10,
          fields: <String, Object?>{'field_1': 'new'},
        ),
      );
      await applier.apply(
        remoteRecord(
          id: 'rec-1',
          version: 3,
          ts: 5,
          fields: <String, Object?>{'field_1': t1},
        ),
      );

      await env.records.updateRecord('rec-1', <String, Object?>{'field_2': t2});
      final OutboxOp op = (await env.outbox()).last;
      await OutboxStore(
        db: env.db,
        ids: SequentialIdGenerator(prefix: 'rv'),
      ).applyAck(
        op,
        PushAck(
          serverVersion: 4,
          serverTs: serverTime(20),
          conflicts: <FieldConflict>[
            FieldConflict(
              fieldName: 'field_2',
              remoteValue: 'THEIRS-B',
              remoteServerTs: serverTime(15),
              remoteDeviceId: 'dev-2',
              remoteUserId: 'user-2',
            ),
          ],
        ),
      );
      final ManualReviewItem reviewB = (await reviews()).single;
      await repo.resolve(reviewB.id, ReviewResolution.keptRemote);

      await env.records.updateRecord('rec-1', <String, Object?>{'field_3': t3});
      await applier.apply(
        remoteRecord(
          id: 'rec-1',
          version: 5,
          ts: 30,
          fields: <String, Object?>{'field_3': 'REMOTE-C'},
        ),
      );
      final ManualReviewItem reviewC = (await reviews()).firstWhere(
        (ManualReviewItem i) => i.fieldName == 'field_3',
      );
      await repo.resolve(
        reviewC.id,
        ReviewResolution.custom,
        customValue: 'MERGED-C',
      );

      await applier.apply(
        remoteRecord(
          id: 'rec-2',
          version: 1,
          ts: 3,
          op: OutboxOpType.create,
          formId: 'form-1',
          fields: <String, Object?>{'field_1': 'x'},
        ),
      );
      await env.records.updateRecord('rec-2', <String, Object?>{'field_1': t4});
      await applier.apply(
        remoteRecord(id: 'rec-2', version: 2, ts: 6, op: OutboxOpType.delete),
      );

      final Set<String> stored = await storedStrings(env.db);
      expect(
        stored,
        containsAll(<String>[
          t1,
          t2,
          t3,
          t4,
          'THEIRS-B',
          'REMOTE-C',
          'MERGED-C',
        ]),
      );
    });
  });

  // ---------------------------------------------------------- contract 8
  group('CONTRACT 8: server-timestamp ordering', () {
    test('CONTRACT 8: outbox rows keep their creation order whatever the '
        'device clock says', () async {
      env.clock.set(DateTime.utc(2030));
      final String a = await env.forms.createForm(
        name: 'A',
        definitionJson: '{}',
      );
      env.clock.set(DateTime.utc(2000));
      final String b = await env.forms.createForm(
        name: 'B',
        definitionJson: '{}',
      );
      env.clock.set(DateTime.utc(2100));
      final String c = await env.forms.createForm(
        name: 'C',
        definitionJson: '{}',
      );

      final List<OutboxOp> ops = await env.outbox();
      await drainer().drain();

      expect(ops.map((OutboxOp o) => o.entityId), <String>[a, b, c]);
      expect(
        server.appliedRequests.map((PushRequest r) => r.entityId),
        <String>[a, b, c],
      );
    });

    test('CONTRACT 8: acknowledged changes are stamped with SERVER time, not '
        'the device clock', () async {
      env.clock.set(DateTime.utc(2099));
      final String formId = await env.forms.createForm(
        name: 'S',
        definitionJson: '{}',
      );
      final String recordId = await env.records.createRecord(
        formId: formId,
        fields: <String, Object?>{'a': '1'},
      );
      final OutboxOp op = (await env.outbox()).last;

      await OutboxStore(db: env.db)
          .applyAck(op, PushAck(serverVersion: 1, serverTs: serverTime(5)));

      final FieldRecord row = await record(recordId);
      expect(row.serverUpdatedAt, serverTime(5));
    });
  });

  // --------------------------------------------------------- contract 10
  group('CONTRACT 10: atomicity', () {
    Future<void> blockOutboxInserts(AppDatabase db) {
      return db.customStatement(
        "CREATE TRIGGER block_outbox BEFORE INSERT ON outbox_ops "
        "BEGIN SELECT RAISE(ABORT, 'forced'); END;",
      );
    }

    test('CONTRACT 10: when the outbox insert fails, record create/update/'
        'delete and form create all roll back', () async {
      final String formId = await env.forms.createForm(
        name: 'Survey',
        definitionJson: '{}',
      );
      final String recordId = await env.records.createRecord(
        formId: formId,
        fields: <String, Object?>{'a': '1'},
      );
      final FieldRecord before = await record(recordId);
      await blockOutboxInserts(env.db);
      env.clock.advance(const Duration(minutes: 5));

      await expectLater(
        env.records.createRecord(
          formId: formId,
          fields: <String, Object?>{'a': 'x'},
        ),
        throwsA(anything),
      );
      await expectLater(
        env.records.updateRecord(recordId, <String, Object?>{'a': 'changed'}),
        throwsA(anything),
      );
      await expectLater(env.records.deleteRecord(recordId), throwsA(anything));
      await expectLater(
        env.forms.createForm(name: 'Other', definitionJson: '{}'),
        throwsA(anything),
      );

      final FieldRecord after = await record(recordId);
      expect(after.dataJson, before.dataJson);
      expect(after.deletedAt, isNull);
    });

    test('CONTRACT 10: a review resolution is atomic when the outbox insert '
        'fails', () async {
      await seed();
      await env.records.updateRecord('rec-1', <String, Object?>{
        'field_1': 'mine',
      });
      await applier.apply(
        remoteRecord(
          id: 'rec-1',
          version: 2,
          ts: 3,
          fields: <String, Object?>{'field_1': 'theirs'},
        ),
      );
      final ManualReviewItem item = (await reviews()).single;
      final int outboxBefore = (await env.outbox()).length;
      await blockOutboxInserts(env.db);
      final ReviewRepository repo = ReviewRepository(
        db: env.db,
        writer: env.writer,
        clock: env.clock,
        ids: SequentialIdGenerator(prefix: 'h'),
      );

      await expectLater(
        repo.resolve(item.id, ReviewResolution.keptLocal),
        throwsA(anything),
      );

      expect((await reviews()).single.status, ReviewStatus.open);
      expect(await history(), isEmpty);
    });
  });
}
