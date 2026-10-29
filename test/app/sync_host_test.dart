import 'package:field_app/app/providers.dart';
import 'package:field_app/app/sync_host.dart';
import 'package:field_app/sync/sync_controller.dart';
import 'package:field_app/sync/sync_coordinator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final class FakeSyncController implements SyncController {
  int starts = 0;
  final List<SyncReason> requests = <SyncReason>[];

  @override
  Future<void> start() async => starts++;
  @override
  Future<void> requestSync(SyncReason reason) async => requests.add(reason);
  @override
  Future<void> dispose() async {}
}

void main() {
  testWidgets('starts once and syncs on resume', (WidgetTester tester) async {
    final FakeSyncController controller = FakeSyncController();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [syncControllerProvider.overrideWithValue(controller)],
        child: const MaterialApp(home: SyncHost(child: Text('content'))),
      ),
    );
    expect(find.text('content'), findsOneWidget);
    expect(controller.starts, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    expect(controller.requests, isEmpty);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(controller.requests, <SyncReason>[SyncReason.resume]);
  });

  testWidgets('stops reacting after removal', (WidgetTester tester) async {
    final FakeSyncController controller = FakeSyncController();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [syncControllerProvider.overrideWithValue(controller)],
        child: const MaterialApp(home: SyncHost(child: Text('content'))),
      ),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(controller.requests, isEmpty);
  });

  testWidgets('without a backend, just shows its child', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: SyncHost(child: Text('content'))),
      ),
    );
    expect(find.text('content'), findsOneWidget);
  });
}
