import 'package:field_app/app/boot_problem_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpPage(
    WidgetTester tester,
    BootProblem problem, {
    Future<void> Function()? onReset,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BootProblemPage(problem: problem, onReset: onReset),
      ),
    );
  }

  testWidgets('key lost explains problem; cancelling does not erase', (
    WidgetTester tester,
  ) async {
    int resets = 0;
    await pumpPage(tester, BootProblem.keyLost, onReset: () async => resets++);
    expect(find.text('Your secure key is missing'), findsOneWidget);
    await tester.tap(find.text('Erase and start fresh'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(resets, 0);
  });

  testWidgets('confirming the erase dialog resets once', (
    WidgetTester tester,
  ) async {
    int resets = 0;
    await pumpPage(
      tester,
      BootProblem.unreadable,
      onReset: () async => resets++,
    );
    await tester.tap(find.text('Erase and start fresh'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Erase'));
    await tester.pumpAndSettle();
    expect(resets, 1);
  });

  testWidgets('encryption unavailable offers no erase button', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester, BootProblem.encryptionUnavailable);
    expect(find.text('Secure storage is unavailable'), findsOneWidget);
    expect(find.text('Erase and start fresh'), findsNothing);
  });

  testWidgets('unexpected offers no erase button', (WidgetTester tester) async {
    await pumpPage(tester, BootProblem.unexpected);
    expect(find.text('Something went wrong while starting'), findsOneWidget);
    expect(find.text('Erase and start fresh'), findsNothing);
  });
}
