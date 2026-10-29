import 'package:field_app/app/app.dart';
import 'package:field_app/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app boots and shows the placeholder home page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: FieldApp()));
    await tester.pumpAndSettle();
    expect(find.text('Loop 1 scaffold OK'), findsOneWidget);
  });

  test('light theme is Material 3 and light', () {
    final ThemeData theme = AppTheme.light();
    expect(theme.useMaterial3, isTrue);
    expect(theme.colorScheme.brightness, Brightness.light);
  });

  test('dark theme is Material 3 and dark', () {
    final ThemeData theme = AppTheme.dark();
    expect(theme.useMaterial3, isTrue);
    expect(theme.colorScheme.brightness, Brightness.dark);
  });
}
