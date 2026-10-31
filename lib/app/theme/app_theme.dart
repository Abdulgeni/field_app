import 'package:flutter/material.dart';

/// Central definition of the app's Material 3 light and dark themes.
///
/// Both brightness modes are derived from the same seed color; contrast
/// of the key color pairs is verified by a test.
abstract final class AppTheme {
  /// Brand seed color from which both color schemes are generated.
  static const Color seed = Color(0xFF2F6F5E);

  /// Font family name. Inter is bundled per NATIVE_SETUP.md ("Fonts");
  /// until then the fallbacks below are used.
  static const String fontFamily = 'Inter';

  /// Fonts tried when Inter is missing, before the platform default.
  static const List<String> fontFallback = <String>[
    'Roboto',
    'Noto Sans',
    'Arial',
  ];

  /// Minimum interactive size, in dp, required by the accessibility bar.
  static const double minTouchTarget = 48;

  /// The light theme.
  static ThemeData light() => _build(Brightness.light);

  /// The dark theme.
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    const Size minSize = Size(64, minTouchTarget);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallback,
      scaffoldBackgroundColor: scheme.surface,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        centerTitle: false,
        scrolledUnderElevation: 2,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        space: 1,
        thickness: 1,
      ),
      listTileTheme: const ListTileThemeData(minVerticalPadding: 12),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(minTouchTarget, minTouchTarget),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: minSize),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: minSize),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: minSize),
      ),
    );
  }
}
