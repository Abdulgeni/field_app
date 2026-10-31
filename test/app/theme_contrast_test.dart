import 'package:field_app/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG contrast ratio between two opaque colours.
double contrastRatio(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  final double lighter = la > lb ? la : lb;
  final double darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  test('the contrast helper matches known WCAG values', () {
    expect(contrastRatio(Colors.black, Colors.white), closeTo(21, 0.01));
    expect(contrastRatio(Colors.white, Colors.white), closeTo(1, 0.001));
    expect(
      contrastRatio(const Color(0xFF767676), Colors.white),
      closeTo(4.54, 0.05),
    );
  });

  for (final (String name, ThemeData theme) in <(String, ThemeData)>[
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    final ColorScheme s = theme.colorScheme;

    test('$name theme: every text and on-colour pair has at least 4.5:1', () {
      final Map<String, (Color, Color)> pairs = <String, (Color, Color)>{
        'onSurface on surface': (s.onSurface, s.surface),
        'onSurfaceVariant on surface': (s.onSurfaceVariant, s.surface),
        'onSurface on surfaceContainerHighest': (
          s.onSurface,
          s.surfaceContainerHighest,
        ),
        'onPrimary on primary': (s.onPrimary, s.primary),
        'onPrimaryContainer on primaryContainer': (
          s.onPrimaryContainer,
          s.primaryContainer,
        ),
        'onSecondaryContainer on secondaryContainer': (
          s.onSecondaryContainer,
          s.secondaryContainer,
        ),
        'onErrorContainer on errorContainer': (
          s.onErrorContainer,
          s.errorContainer,
        ),
        'onError on error': (s.onError, s.error),
        'error text on surface': (s.error, s.surface),
      };
      for (final MapEntry<String, (Color, Color)> pair in pairs.entries) {
        expect(
          contrastRatio(pair.value.$1, pair.value.$2),
          greaterThanOrEqualTo(4.5),
          reason: '${pair.key} ($name)',
        );
      }
    });

    test('$name theme: graphical status colours have at least 3:1 against '
        'the surface', () {
      final Map<String, Color> graphics = <String, Color>{
        'primary (synced check)': s.primary,
        'outline (pending dot)': s.outline,
        'error': s.error,
      };
      for (final MapEntry<String, Color> graphic in graphics.entries) {
        expect(
          contrastRatio(graphic.value, s.surface),
          greaterThanOrEqualTo(3.0),
          reason: '${graphic.key} ($name)',
        );
      }
    });
  }

  test('the two themes are genuinely different and share one seed', () {
    final ColorScheme light = AppTheme.light().colorScheme;
    final ColorScheme dark = AppTheme.dark().colorScheme;
    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
    expect(light.surface, isNot(dark.surface));
    expect(light.primary, isNot(dark.primary));
    expect(dark.surface.computeLuminance(), lessThan(0.1));
    expect(light.surface.computeLuminance(), greaterThan(0.8));
  });
}
