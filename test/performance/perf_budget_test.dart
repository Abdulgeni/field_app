import 'package:field_app/app/providers.dart';
import 'package:field_app/app/theme/app_theme.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/remote/pull_api.dart';
import 'package:field_app/data/repositories/record_list_repository.dart';
import 'package:field_app/domain/geo.dart';
import 'package:field_app/domain/merge.dart';
import 'package:field_app/domain/record_sync_status.dart';
import 'package:field_app/features/records/records_page.dart';
import 'package:field_app/sync/outbox_drainer.dart';
import 'package:field_app/sync/outbox_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_pull_api.dart';
import '../support/fake_sync_api.dart';
import '../support/test_env.dart';
import '../support/ui_fixtures.dart';

// These are REGRESSION GUARDS, not measurements: budgets are generous
// (roughly 10x what a normal machine needs) so only accidental
// quadratic behaviour or per-item work in the wrong place fails them.
// Profile with DevTools on a device for real numbers (see README).

void main() {
  test('PERF: deriving sync state over 200k outbox snapshots stays under '
      '2 s', () {
    final List<OutboxSnapshot> ops = <OutboxSnapshot>[
      for (int i = 0; i < 200000; i++)
        OutboxSnapshot(
          status: OutboxStatus.values[i % 3],
          attemptCount: i % 5,
          lastError: i % 11 == 0 ? 'HTTP 503' : null,
        ),
    ];
    final Stopwatch watch = Stopwatch()..start();
    for (int round = 0; round < 10; round++) {
      deriveRecordSyncState(serverVersion: 1, ops: ops);
    }
    watch.stop();
    expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
  });

  test('PERF: planning and walking a 5000-tile region stays under 1 s', () {
    final GeoBounds bounds = GeoBounds.around(GeoPoint(9.0, 38.75), 8);
    final Stopwatch watch = Stopwatch()..start();
    final RegionPlan plan = RegionPlan(
      bounds: bounds,
      minZoom: 10,
      maxZoom: 15,
    );
    int walked = 0;
    for (final TileCoord tile in plan.tiles) {
      walked += tile.z > 0 ? 1 : 0;
    }
    watch.stop();
    expect(walked, plan.tileCount);
    expect(watch.elapsed, lessThan(const Duration(seconds: 1)));
  });

  test('PERF: merging a change of 5000 fields into a 5000-field record '
      'stays under 2 s', () {
    final Map<String, Object?> data = <String, Object?>{
      for (int i = 0; i < 5000; i++) 'f$i': 'value $i',
    };
    final Map<String, int> stamps = <String, int>{
      for (int i = 0; i < 5000; i++) 'f$i': serverMs(1),
    };
    final RemoteChange change = remoteRecord(
      id: 'rec-1',
      version: 2,
      ts: 5,
      fields: <String, Object?>{
        for (int i = 0; i < 5000; i++) 'f$i': 'changed $i',
      },
    );
    final Stopwatch watch = Stopwatch()..start();
    final RecordMergePlan plan = mergeRemoteRecordChange(
      local: LocalRecordSnapshot(
        data: data,
        fieldTimestamps: stamps,
        serverVersion: 1,
        serverUpdatedAt: serverTime(1),
        deleted: false,
        pending: const <String, PendingFieldEdit>{},
      ),
      change: change,
    );
    watch.stop();
    expect(plan.data['f4999'], 'changed 4999');
    expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
  });

  test('PERF: listing 300 records with their outbox rows, and draining 301 '
      'ops, stay within budget', () async {
    final TestEnv env = TestEnv.create();
    addTearDown(env.dispose);
    final String formId = await env.forms.createForm(
      name: 'Survey',
      definitionJson: '{}',
    );
    for (int i = 0; i < 300; i++) {
      await env.records.createRecord(
        formId: formId,
        fields: <String, Object?>{'name': 'Person $i'},
      );
    }
    final RecordListRepository repo = RecordListRepository(db: env.db);

    final Stopwatch listWatch = Stopwatch()..start();
    final List<RecordListItem> items = await repo.watchItems(formId).first;
    listWatch.stop();
    expect(items, hasLength(300));
    expect(listWatch.elapsed, lessThan(const Duration(seconds: 3)));

    final FakeServer server = FakeServer();
    final OutboxDrainer drainer = OutboxDrainer(
      store: OutboxStore(db: env.db),
      api: server,
      clock: env.clock,
      random: seededRandom(),
    );
    final Stopwatch drainWatch = Stopwatch()..start();
    final DrainSummary summary = await drainer.drain();
    drainWatch.stop();
    expect(summary.acked, 301);
    expect(await env.outbox(), isEmpty);
    expect(drainWatch.elapsed, lessThan(const Duration(seconds: 20)));
  });

  testWidgets('PERF: a 1000-record list builds only the visible rows', (
    WidgetTester tester,
  ) async {
    final List<RecordListItem> items = <RecordListItem>[
      for (int i = 0; i < 1000; i++)
        fixtureItem('r$i', 'Person $i', SyncStatus.synced),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          formProvider('f1')
              .overrideWith((ref) => Stream<FieldForm?>.value(fixtureForm())),
          recordItemsProvider('f1')
              .overrideWith((ref) => Stream<List<RecordListItem>>.value(items)),
          retryRecordSyncProvider.overrideWithValue((String id) async {}),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const RecordsPage(formId: 'f1'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    final int built = find.byType(ListTile).evaluate().length;
    expect(built, greaterThan(3));
    expect(built, lessThan(40));
  });

  test('PERF: the scripted fixtures used above stay cheap to build', () {
    final Stopwatch watch = Stopwatch()..start();
    final List<RecordListItem> items = <RecordListItem>[
      for (int i = 0; i < 5000; i++)
        fixtureItem('r$i', 'Person $i', SyncStatus.pending),
    ];
    watch.stop();
    expect(items, hasLength(5000));
    expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
  });
}
