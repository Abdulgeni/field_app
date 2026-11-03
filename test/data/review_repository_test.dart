import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/repositories/repository_exceptions.dart';
import 'package:field_app/data/repositories/review_repository.dart';
import 'package:field_app/sync/remote_applier.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_pull_api.dart';
import '../support/fakes.dart';
import '../support/test_env.dart';

void main() {
  late TestEnv env;
  late ReviewRepository repo;
  late ManualReviewItem item;

  setUp(() async {
    env = TestEnv.create();
    final applier = RemoteApplier(
      db: env.db,
      ids: SequentialIdGenerator(prefix: 'c'),
    );
    await applier.apply(
      remoteForm(
        id: 'form-1',
        version: 1,
        ts: 1,
        op: OutboxOpType.create,
        fields: {'name': 'Survey'},
      ),
    );
    await applier.apply(
      remoteRecord(
        id: 'rec-1',
        version: 1,
        ts: 2,
        op: OutboxOpType.create,
        formId: 'form-1',
        fields: {'field_1': 'base'},
      ),
    );
    await env.records.updateRecord('rec-1', {'field_1': 'mine'});
    await applier.apply(
      remoteRecord(
        id: 'rec-1',
        version: 3,
        ts: 3,
        fields: {'field_1': 'theirs'},
      ),
    );
    item = await env.db.select(env.db.manualReviewItems).getSingle();
    repo = ReviewRepository(
      db: env.db,
      writer: env.writer,
      clock: env.clock,
      ids: SequentialIdGenerator(prefix: 'h'),
    );
  });
  tearDown(() => env.dispose());

  Future<ManualReviewItem> reloaded() => (env.db.select(
    env.db.manualReviewItems,
  )..where((t) => t.id.equals(item.id))).getSingle();

  test(
    'keep theirs resolves without a write, keeps local text in history',
    () async {
      final done = await repo.resolve(item.id, ReviewResolution.keptRemote);
      expect(done, isTrue);
      expect((await reloaded()).status, ReviewStatus.resolved);
      expect(await env.outbox(), isEmpty);
      final rows = await env.db.select(env.db.conflictHistories).get();
      expect(rows, hasLength(1));
      expect(rows.single.losingValue, '"mine"');
      expect(rows.single.outcome, ConflictOutcome.discardedByReviewer);
    },
  );

  test(
    'keep mine writes through outbox and keeps remote text in history',
    () async {
      final done = await repo.resolve(item.id, ReviewResolution.keptLocal);
      expect(done, isTrue);
      final ops = await env.outbox();
      expect(ops, hasLength(1));
      expect(ops.single.payload, '{"fields":{"field_1":"mine"}}');
      final rows = await env.db.select(env.db.conflictHistories).get();
      expect(rows, hasLength(1));
      expect(rows.single.losingValue, '"theirs"');
    },
  );

  test('custom value writes and both old versions preserved', () async {
    final done = await repo.resolve(
      item.id,
      ReviewResolution.custom,
      customValue: 'both',
    );
    expect(done, isTrue);
    expect(
      (await env.outbox()).single.payload,
      '{"fields":{"field_1":"both"}}',
    );
    final losers =
        (await env.db.select(env.db.conflictHistories).get())
            .map((r) => r.losingValue)
            .toList()
          ..sort();
    expect(losers, ['"mine"', '"theirs"']);
  });

  test('resolving twice returns false the second time', () async {
    await repo.resolve(item.id, ReviewResolution.keptLocal);
    expect(await repo.resolve(item.id, ReviewResolution.keptRemote), isFalse);
  });

  test('unknown item id resolves to false', () async {
    expect(await repo.resolve('nope', ReviewResolution.keptLocal), isFalse);
  });

  test('keep mine on deleted record throws and leaves item open', () async {
    await env.records.deleteRecord('rec-1');
    await expectLater(
      repo.resolve(item.id, ReviewResolution.keptLocal),
      throwsA(isA<EntityDeletedException>()),
    );
    expect((await reloaded()).status, ReviewStatus.open);
  });

  test('watchOpen lists only open items', () async {
    expect(await repo.watchOpen().first, hasLength(1));
    await repo.resolve(item.id, ReviewResolution.keptRemote);
    expect(await repo.watchOpen().first, isEmpty);
  });
}
