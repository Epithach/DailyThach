import 'package:material_ui/material_ui.dart';

/// Couleurs de la maquette, nommées par leur rôle et non par leur teinte.
///
/// Un widget lit `context.colors.ink`, jamais `Color(0xFF111113)` : il suit
/// ainsi le thème clair, sombre ou contrasté sans aucune condition.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.ink,
    required this.muted,
    required this.line,
    required this.fill,
    required this.knob,
    required this.accent,
    required this.onInk,
    required this.danger,
    required this.target,
    required this.success,
    required this.glass,
    required this.sheet,
    required this.veil,
    required this.edge,
    required this.bodyBase,
    required this.bodyMuscle,
  });

  final Color background;

  /// Texte principal et boutons pleins.
  final Color ink;

  /// Texte secondaire.
  final Color muted;
  final Color line;

  /// Fond des champs et des boutons doux.
  final Color fill;

  /// Pastille mobile des sélecteurs.
  final Color knob;
  final Color accent;

  /// Texte posé sur [ink].
  final Color onInk;
  final Color danger;

  /// Ligne d'objectif des graphiques.
  final Color target;
  final Color success;
  final Color glass;
  final Color sheet;
  final Color veil;
  final Color edge;

  /// Silhouette et muscles au repos du schéma du corps.
  final Color bodyBase;
  final Color bodyMuscle;

  static const light = AppColors(
    background: Color(0xFFFFFFFF),
    ink: Color(0xFF111113),
    muted: Color(0xFF66666C),
    line: Color(0xFFE7E7EA),
    fill: Color(0xFFF4F4F6),
    knob: Color(0xFFFFFFFF),
    accent: Color(0xFF2340C4),
    onInk: Color(0xFFFFFFFF),
    danger: Color(0xFFB3261E),
    target: Color(0xFFB4400F),
    success: Color(0xFF00765E),
    glass: Color(0x9EFFFFFF),
    sheet: Color(0xD1FFFFFF),
    veil: Color(0x59F5F5F7),
    edge: Color(0x0F111113),
    bodyBase: Color(0xFFF3F3F5),
    bodyMuscle: Color(0xFFE6E6E9),
  );

  static const dark = AppColors(
    background: Color(0xFF0D0D0F),
    ink: Color(0xFFF5F5F7),
    muted: Color(0xFFA3A3AB),
    line: Color(0xFF2B2B30),
    fill: Color(0xFF1C1C20),
    knob: Color(0xFF3A3A41),
    accent: Color(0xFF93A5FF),
    onInk: Color(0xFF111113),
    danger: Color(0xFFFF8F85),
    target: Color(0xFFFF9F66),
    success: Color(0xFF4FD1A5),
    glass: Color(0x991E1E23),
    sheet: Color(0xD118181C),
    veil: Color(0x660A0A0C),
    edge: Color(0x1AFFFFFF),
    bodyBase: Color(0xFF222227),
    bodyMuscle: Color(0xFF34343B),
  );

  @override
  AppColors copyWith({
    Color? ink,
    Color? muted,
    Color? line,
    Color? fill,
    Color? accent,
    Color? danger,
    Color? target,
    Color? success,
  }) => AppColors(
    background: background,
    ink: ink ?? this.ink,
    muted: muted ?? this.muted,
    line: line ?? this.line,
    fill: fill ?? this.fill,
    knob: knob,
    accent: accent ?? this.accent,
    onInk: onInk,
    danger: danger ?? this.danger,
    target: target ?? this.target,
    success: success ?? this.success,
    glass: glass,
    sheet: sheet,
    veil: veil,
    edge: edge,
    bodyBase: bodyBase,
    bodyMuscle: bodyMuscle,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: mix(background, other.background),
      ink: mix(ink, other.ink),
      muted: mix(muted, other.muted),
      line: mix(line, other.line),
      fill: mix(fill, other.fill),
      knob: mix(knob, other.knob),
      accent: mix(accent, other.accent),
      onInk: mix(onInk, other.onInk),
      danger: mix(danger, other.danger),
      target: mix(target, other.target),
      success: mix(success, other.success),
      glass: mix(glass, other.glass),
      sheet: mix(sheet, other.sheet),
      veil: mix(veil, other.veil),
      edge: mix(edge, other.edge),
      bodyBase: mix(bodyBase, other.bodyBase),
      bodyMuscle: mix(bodyMuscle, other.bodyMuscle),
    );
  }
}

/// Couleurs que l'utilisateur donne à ses catégories et à ses libellés.
/// Toujours accompagnées d'un nom : la couleur seule ne porte pas le sens.
abstract final class TagColors {
  static const all = [
    Color(0xFF4E82EE),
    Color(0xFF2FA36B),
    Color(0xFFE2672B),
    Color(0xFFE05F93),
    Color(0xFF9B6BDB),
    Color(0xFFD1900F),
  ];

  static const names = ['Bleu', 'Vert', 'Orange', 'Rose', 'Violet', 'Ocre'];

  static Color at(int index) => all[index % all.length];
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
