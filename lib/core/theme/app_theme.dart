import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Styles de texte de la maquette.
abstract final class AppText {
  static const display = TextStyle(
    fontSize: 64,
    height: 1.05,
    fontWeight: FontWeight.w500,
    letterSpacing: -3.4,
  );
  static const number = TextStyle(
    fontSize: 40,
    height: 1.05,
    fontWeight: FontWeight.w500,
    letterSpacing: -1.6,
  );
  static const title = TextStyle(
    fontSize: 28,
    height: 1.12,
    fontWeight: FontWeight.w600,
    letterSpacing: -.84,
  );
  static const sheetTitle = TextStyle(
    fontSize: 24,
    height: 1.15,
    fontWeight: FontWeight.w600,
    letterSpacing: -.5,
  );
  static const heading = TextStyle(fontSize: 17, fontWeight: FontWeight.w600);
  static const body = TextStyle(fontSize: 16, height: 1.35);
  static const strong = TextStyle(
    fontSize: 16,
    height: 1.35,
    fontWeight: FontWeight.w600,
  );
  static const small = TextStyle(fontSize: 14, height: 1.35);
  static const caption = TextStyle(fontSize: 13, height: 1.35);
}

abstract final class AppTheme {
  static final light = from(AppColors.light, Brightness.light);
  static final dark = from(AppColors.dark, Brightness.dark);

  static ThemeData from(AppColors colors, Brightness brightness) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: colors.accent,
          brightness: brightness,
        ).copyWith(
          primary: colors.ink,
          onPrimary: colors.onInk,
          surface: colors.background,
          onSurface: colors.ink,
          onSurfaceVariant: colors.muted,
          outline: colors.muted,
          outlineVariant: colors.line,
          error: colors.danger,
        );
    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: 'Geist',
      scaffoldBackgroundColor: colors.background,
      splashFactory: NoSplash.splashFactory,
      textSelectionTheme: TextSelectionThemeData(cursorColor: colors.accent),
      extensions: [colors],
    );
  }
}
