import 'package:field_app/app/app.dart';
import 'package:field_app/app/providers.dart';
import 'package:field_app/app/theme/app_theme.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app boots into the forms screen with an empty state', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          formsProvider.overrideWith(
            (ref) => Stream<List<FieldForm>>.value(const <FieldForm>[]),
          ),
        ],
        child: const FieldApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Forms'), findsOneWidget);
    expect(find.text('No forms yet'), findsOneWidget);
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
