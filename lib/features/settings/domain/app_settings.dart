import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../../core/theme/app_colors.dart';

/// Réglages d'apparence choisis par l'utilisateur.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.contrast = AppContrast.standard,
    this.accent = AccentColor.blue,
  });

  /// Une valeur absente ou inconnue reprend le réglage d'origine : l'app
  /// démarre toujours, même avec des données d'une autre version.
  factory AppSettings.fromJson(Map<String, Object?> json) => AppSettings(
    themeMode: ThemeMode.values.asNameMap()[json['theme']] ?? ThemeMode.system,
    contrast:
        AppContrast.values.asNameMap()[json['contrast']] ??
        AppContrast.standard,
    accent: AccentColor.values.asNameMap()[json['accent']] ?? AccentColor.blue,
  );

  final ThemeMode themeMode;
  final AppContrast contrast;
  final AccentColor accent;

  AppSettings copyWith({
    ThemeMode? themeMode,
    AppContrast? contrast,
    AccentColor? accent,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    contrast: contrast ?? this.contrast,
    accent: accent ?? this.accent,
  );

  Map<String, Object?> toJson() => {
    'theme': themeMode.name,
    'contrast': contrast.name,
    'accent': accent.name,
  };

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.themeMode == themeMode &&
      other.contrast == contrast &&
      other.accent == accent;

  @override
  int get hashCode => Object.hash(themeMode, contrast, accent);
}
