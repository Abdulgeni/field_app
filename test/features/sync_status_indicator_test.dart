import 'package:field_app/app/theme/app_theme.dart';
import 'package:field_app/domain/record_sync_status.dart';
import 'package:field_app/features/sync_status/sync_status_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpIndicator(
    WidgetTester tester,
    RecordSyncState state, {
    VoidCallback? onRetry,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Center(
            child: SyncStatusIndicator(state: state, onRetry: onRetry ?? () {}),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('pending shows a "Waiting to sync" tooltip', (
    WidgetTester tester,
  ) async {
    await pumpIndicator(
      tester,
      const RecordSyncState(status: SyncStatus.pending),
    );
    expect(find.byTooltip('Waiting to sync'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(ActionChip), findsNothing);
  });

  testWidgets('syncing shows a progress ring', (WidgetTester tester) async {
    await pumpIndicator(
      tester,
      const RecordSyncState(status: SyncStatus.syncing),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('synced shows a check icon', (WidgetTester tester) async {
    await pumpIndicator(
      tester,
      const RecordSyncState(status: SyncStatus.synced),
    );
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
  });

  testWidgets('failed shows a chip that retries on tap', (
    WidgetTester tester,
  ) async {
    int retries = 0;
    await pumpIndicator(
      tester,
      const RecordSyncState(status: SyncStatus.failed, reason: 'HTTP 422'),
      onRetry: () => retries++,
    );
    expect(find.byType(ActionChip), findsOneWidget);
    await tester.tap(find.byType(ActionChip));
    expect(retries, 1);
  });

  testWidgets('every state occupies at least 48x48 dp', (
    WidgetTester tester,
  ) async {
    for (final SyncStatus status in SyncStatus.values) {
      await pumpIndicator(tester, RecordSyncState(status: status));
      final Size size = tester.getSize(find.byKey(SyncStatusIndicator.boxKey));
      expect(size.width >= 48, isTrue, reason: status.name);
      expect(size.height >= 48, isTrue, reason: status.name);
    }
  });
}
