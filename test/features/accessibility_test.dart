import 'package:field_app/app/map_providers.dart';
import 'package:field_app/app/providers.dart';
import 'package:field_app/app/theme/app_theme.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/maps/offline_region_store.dart';
import 'package:field_app/data/repositories/record_list_repository.dart';
import 'package:field_app/domain/record_sync_status.dart';
import 'package:field_app/features/forms/forms_page.dart';
import 'package:field_app/features/map/offline_regions_page.dart';
import 'package:field_app/features/records/records_page.dart';
import 'package:field_app/features/review/conflict_history_page.dart';
import 'package:field_app/features/review/review_queue_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_fakes.dart';
import '../support/ui_fixtures.dart';

final class _Screen {
  const _Screen(this.name, this.page, this.overrides);
  final String name;
  final Widget page;
  final List<Object> Function() overrides;
}

List<Object> _recordContext() => <Object>[
      recordProvider('rec-1').overrideWith(
        (ref) => Stream<FieldRecord?>.value(fixtureRecord('rec-1')),
      ),
      formProvider('f1').overrideWith(
        (ref) => Stream<FieldForm?>.value(fixtureForm()),
      ),
      deviceIdProvider.overrideWithValue('dev-1'),
    ];

final List<_Screen> screens = <_Screen>[
  _Screen('forms', const FormsPage(), () => <Object>[
        formsProvider.overrideWith(
          (ref) => Stream<List<FieldForm>>.value(<FieldForm>[
            fixtureForm(),
            fixtureForm(id: 'f2', name: 'Water points'),
          ]),
        ),
        openReviewItemsProvider.overrideWith(
          (ref) => Stream<List<ManualReviewItem>>.value(
            <ManualReviewItem>[fixtureReview()],
          ),
        ),
      ]),
  _Screen('records', const RecordsPage(formId: 'f1'), () => <Object>[
        formProvider('f1').overrideWith(
          (ref) => Stream<FieldForm?>.value(fixtureForm()),
        ),
        recordItemsProvider('f1').overrideWith(
          (ref) => Stream<List<RecordListItem>>.value(<RecordListItem>[
            fixtureItem('r1', 'Ann', SyncStatus.pending),
            fixtureItem('r2', 'Bo', SyncStatus.syncing),
            fixtureItem('r3', 'Cy', SyncStatus.synced),
            fixtureItem(
              'r4',
              'Di',
              SyncStatus.failed,
              reason: 'HTTP 422: bad shape',
            ),
          ]),
        ),
        retryRecordSyncProvider.overrideWithValue((String id) async {}),
      ]),
  _Screen('review queue', const ReviewQueuePage(), () => <Object>[
        ..._recordContext(),
        openReviewItemsProvider.overrideWith(
          (ref) => Stream<List<ManualReviewItem>>.value(
            <ManualReviewItem>[fixtureReview()],
          ),
        ),
      ]),
  _Screen('conflict history', const ConflictHistoryPage(), () => <Object>[
        ..._recordContext(),
        conflictHistoryProvider.overrideWith(
          (ref) => Stream<List<ConflictHistory>>.value(
            <ConflictHistory>[fixtureHistory()],
          ),
        ),
      ]),
  _Screen('offline maps', const OfflineRegionsPage(), () => <Object>[
        tileSourceProvider.overrideWithValue(testSource),
        offlineRegionsProvider.overrideWith(
          (ref) async => <OfflineRegion>[
            fixtureRegion('a', 'Done site', complete: true),
            fixtureRegion('b', 'Half site', complete: false),
          ],
        ),
        deleteOfflineRegionProvider
            .overrideWithValue((String id) async => true),
      ]),
];

Future<void> pumpScreen(
  WidgetTester tester,
  _Screen screen, {
  required Brightness brightness,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: screen.overrides().cast(),
      child: MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode:
            brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
        builder: (BuildContext context, Widget? home) =>
            MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: home ?? const SizedBox.shrink(),
        ),
        home: screen.page,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
}

void main() {
  for (final _Screen screen in screens) {
    for (final Brightness brightness in Brightness.values) {
      testWidgets('A11Y ${screen.name} (${brightness.name}): tap targets, '
          'labels and text contrast', (WidgetTester tester) async {
        final SemanticsHandle handle = tester.ensureSemantics();
        await pumpScreen(tester, screen, brightness: brightness);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }

    testWidgets(
        'LARGE TEXT ${screen.name}: nothing overflows at 200 percent '
        'on a small phone', (WidgetTester tester) async {
      await pumpScreen(
        tester,
        screen,
        brightness: Brightness.light,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
