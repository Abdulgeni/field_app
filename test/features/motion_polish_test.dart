import 'package:field_app/app/theme/app_theme.dart';
import 'package:field_app/domain/record_sync_status.dart';
import 'package:field_app/features/common/skeleton.dart';
import 'package:field_app/features/sync_status/sync_status_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget app(Widget child, {bool reduce = false, double textScale = 1}) {
  return MaterialApp(
    theme: AppTheme.light(),
    builder: (BuildContext context, Widget? home) {
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reduce,
          textScaler: TextScaler.linear(textScale),
        ),
        child: home ?? const SizedBox.shrink(),
      );
    },
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('the skeleton pulses by default and is labelled "Loading"', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(app(const SkeletonList()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.binding.transientCallbackCount, greaterThan(0));
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
  });

  testWidgets('with reduced motion the skeleton is still and runs no '
      'animation', (WidgetTester tester) async {
    await tester.pumpWidget(app(const SkeletonList(), reduce: true));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('an empty state never overflows at 200 percent text on a '
      'small screen and keeps its content reachable', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(960, 1440);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        EmptyState(
          icon: Icons.edit_note,
          title: 'No records yet',
          message: 'Tap New record to collect your first one. It saves '
              'instantly, even offline, and syncs when you are back online.',
          action: FilledButton(
            onPressed: () {},
            child: const Text('New record'),
          ),
        ),
        textScale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('No records yet'), findsOneWidget);
    await tester.drag(
        find.byType(SingleChildScrollView), const Offset(0, -400));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('New record'), findsOneWidget);
  });

  testWidgets('an empty state in a roomy space is centred and shows its '
      'action', (WidgetTester tester) async {
    await tester.pumpWidget(
      app(
        EmptyState(
          icon: Icons.history,
          title: 'No conflicts so far',
          message: 'Replaced values are kept here.',
          action: TextButton(onPressed: () {}, child: const Text('Okay')),
        ),
      ),
    );
    expect(find.text('No conflicts so far'), findsOneWidget);
    expect(find.text('Okay'), findsOneWidget);
    final Offset center =
        tester.getCenter(find.text('No conflicts so far'));
    expect(center.dx, closeTo(400, 1));
  });

  testWidgets('with reduced motion a status change is applied immediately',
      (WidgetTester tester) async {
    Widget indicator(SyncStatus status) => app(
          SyncStatusIndicator(
            state: RecordSyncState(status: status),
            onRetry: () {},
          ),
          reduce: true,
        );

    await tester.pumpWidget(indicator(SyncStatus.pending));
    expect(find.byTooltip('Waiting to sync'), findsOneWidget);
    await tester.pumpWidget(indicator(SyncStatus.synced));
    await tester.pump();
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    expect(find.byTooltip('Waiting to sync'), findsNothing);
  });
}
