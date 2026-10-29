import 'dart:convert';

import 'package:field_app/app/providers.dart';
import 'package:field_app/app/theme/app_theme.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/repositories/record_list_repository.dart';
import 'package:field_app/domain/record_sync_status.dart';
import 'package:field_app/features/common/skeleton.dart';
import 'package:field_app/features/records/records_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final DateTime t = DateTime.utc(2026, 10, 28, 8);
  final FieldForm form = FieldForm(
    id: 'f1',
    name: 'Survey',
    definitionJson: '{"fields":[{"key":"name","label":"Name"}]}',
    definitionVersion: 1,
    createdAt: t,
    updatedAt: t,
    serverVersion: null,
    serverUpdatedAt: null,
    deletedAt: null,
  );

  RecordListItem item(String id, String name, RecordSyncState sync) {
    return RecordListItem(
      record: FieldRecord(
        id: id,
        formId: 'f1',
        dataJson: jsonEncode(<String, Object?>{'name': name}),
        fieldServerTimestampsJson: '{}',
        createdAt: t,
        updatedAt: t,
        serverVersion: null,
        serverUpdatedAt: null,
        deletedAt: null,
      ),
      sync: sync,
    );
  }

  Future<void> pumpPage(
    WidgetTester tester,
    Stream<List<RecordListItem>> items, {
    List<String>? retried,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          formProvider('f1')
              .overrideWith((ref) => Stream<FieldForm?>.value(form)),
          recordItemsProvider('f1').overrideWith((ref) => items),
          retryRecordSyncProvider.overrideWithValue(
            (String id) async => retried?.add(id),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const RecordsPage(formId: 'f1'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('lists records by their first field value', (
    WidgetTester tester,
  ) async {
    await pumpPage(
      tester,
      Stream<List<RecordListItem>>.value(<RecordListItem>[
        item('r1', 'Ann', const RecordSyncState(status: SyncStatus.synced)),
        item('r2', 'Bo', const RecordSyncState(status: SyncStatus.synced)),
      ]),
    );
    expect(find.text('Survey'), findsOneWidget);
    expect(find.text('Ann'), findsOneWidget);
    expect(find.text('Bo'), findsOneWidget);
  });

  testWidgets('shows each status and failure reason', (
    WidgetTester tester,
  ) async {
    await pumpPage(
      tester,
      Stream<List<RecordListItem>>.value(<RecordListItem>[
        item('r1', 'One', const RecordSyncState(status: SyncStatus.pending)),
        item('r2', 'Two', const RecordSyncState(status: SyncStatus.syncing)),
        item('r3', 'Three', const RecordSyncState(status: SyncStatus.synced)),
        item(
          'r4',
          'Four',
          const RecordSyncState(
            status: SyncStatus.failed,
            reason: 'HTTP 422: bad',
          ),
        ),
      ]),
    );
    expect(find.byTooltip('Waiting to sync'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    expect(find.byType(ActionChip), findsOneWidget);
    expect(find.text("Couldn't sync: HTTP 422: bad"), findsOneWidget);
  });

  testWidgets('tapping Retry retries that record', (WidgetTester tester) async {
    final List<String> retried = <String>[];
    await pumpPage(
      tester,
      Stream<List<RecordListItem>>.value(<RecordListItem>[
        item(
          'r4',
          'Four',
          const RecordSyncState(status: SyncStatus.failed, reason: 'bad'),
        ),
      ]),
      retried: retried,
    );
    await tester.tap(find.byType(ActionChip));
    expect(retried, <String>['r4']);
  });

  testWidgets('empty list shows the empty state', (WidgetTester tester) async {
    await pumpPage(
      tester,
      Stream<List<RecordListItem>>.value(const <RecordListItem>[]),
    );
    expect(find.text('No records yet'), findsOneWidget);
  });

  testWidgets('loading shows a skeleton, not a spinner', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester, const Stream<List<RecordListItem>>.empty());
    expect(find.byType(SkeletonList), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
