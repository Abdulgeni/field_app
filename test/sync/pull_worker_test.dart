import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/remote/pull_api.dart';
import 'package:field_app/sync/pull_worker.dart';
import 'package:field_app/sync/remote_applier.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_pull_api.dart';
import '../support/fakes.dart';
import '../support/test_env.dart';

void main() {
  late TestEnv env;
  late FakePullApi api;
  late PullWorker worker;

  final formCreate = remoteForm(
    id: 'form-1',
    version: 1,
    ts: 1,
    op: OutboxOpType.create,
    fields: {'name': 'Survey'},
  );
  final recordCreate = remoteRecord(
    id: 'rec-1',
    version: 1,
    ts: 2,
    op: OutboxOpType.create,
    formId: 'form-1',
    fields: {'field_1': 'base'},
  );

  setUp(() {
    env = TestEnv.create();
    api = FakePullApi();
    worker = PullWorker(
      db: env.db,
      api: api,
      applier: RemoteApplier(db: env.db, ids: SequentialIdGenerator(prefix: 'c')),
    );
  });
  tearDown(() => env.dispose());

  Future<String?> cursor() async {
    final row = await (env.db.select(env.db.appMeta)
          ..where((t) => t.entryKey.equals(PullWorker.cursorKey)))
        .getSingleOrNull();
    return row?.entryValue;
  }

  test('applies a page, saves the cursor, continues next time', () async {
    api.pages.add(pullPage([formCreate, recordCreate], next: 'c1'));
    final first = await worker.pull();
    final second = await worker.pull();
    expect(first.applied, 2);
    expect(first.stop, PullStop.caughtUp);
    expect(await cursor(), 'c1');
    expect(second.applied, 0);
    expect(api.cursorsSeen, [null, 'c1']);
  });

  test('follows hasMore across pages', () async {
    api.pages
      ..add(pullPage([formCreate], next: 'c1', more: true))
      ..add(pullPage([recordCreate], next: 'c2'));
    final summary = await worker.pull();
    expect(summary.applied, 2);
    expect(summary.stop, PullStop.caughtUp);
    expect(api.cursorsSeen, [null, 'c1']);
    expect(await cursor(), 'c2');
  });

  test('record before its form stops the pull without advancing cursor',
      () async {
    api.pages.add(pullPage([recordCreate], next: 'c1'));
    final stuck = await worker.pull();
    expect(stuck.stop, PullStop.missingParent);
    expect(await cursor(), isNull);
    api.pages.add(pullPage([formCreate, recordCreate], next: 'c1'));
    final recovered = await worker.pull();
    expect(recovered.stop, PullStop.caughtUp);
    expect(
      (await env.db.select(env.db.fieldRecords).get()).length,
      1,
    );
  });

  test('a failing server call keeps the cursor and applies nothing', () async {
    api.failure = Exception('boom');
    final summary = await worker.pull();
    expect(summary.stop, PullStop.failed);
    expect(await cursor(), isNull);
  });

  test('re-pulling an applied page is idempotent', () async {
    final edit = remoteRecord(
      id: 'rec-1',
      version: 2,
      ts: 3,
      fields: {'field_1': 'v2'},
    );
    final all = <RemoteChange>[formCreate, recordCreate, edit];
    api.pages.add(pullPage(all, next: 'c1'));
    await worker.pull();
    await (env.db.delete(env.db.appMeta)
          ..where((t) => t.entryKey.equals(PullWorker.cursorKey)))
        .go();
    api.pages.add(pullPage(all, next: 'c1'));
    final again = await worker.pull();
    expect(again.applied, 0);
    expect(again.ignored, 3);
    expect(
      await env.db.select(env.db.conflictHistories).get(),
      isEmpty,
    );
  });
}
