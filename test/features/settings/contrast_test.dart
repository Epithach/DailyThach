import 'dart:math' as math;

import 'package:dailythach/core/theme/app_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Rapport de contraste défini par les règles d'accessibilité WCAG.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + .05) / (math.min(la, lb) + .05);
}

void main() {
  for (final brightness in Brightness.values) {
    for (final contrast in AppContrast.values) {
      for (final accent in AccentColor.values) {
        test('textes lisibles : ${brightness.name}, ${contrast.name}, '
            '${accent.name}', () {
          final colors = AppColors.resolve(
            brightness: brightness,
            contrast: contrast,
            accent: accent,
          );
          final minimum = contrast == AppContrast.high ? 7.0 : 4.5;
          final pairs = {
            for (final (name, text) in [
              ('texte', colors.ink),
              ('texte secondaire', colors.muted),
              ('couleur principale', colors.accent),
              ('danger', colors.danger),
              ('objectif', colors.target),
              ('réussite', colors.success),
            ]) ...{
              '$name sur fond': (text, colors.background),
              '$name sur champ': (text, colors.fill),
            },
            'texte sur pastille': (colors.ink, colors.knob),
            'texte de bouton': (colors.onInk, colors.ink),
            'texte de suppression': (colors.background, colors.danger),
          };
          for (final MapEntry(key: name, value: (text, background))
              in pairs.entries) {
            expect(
              contrastRatio(text, background),
              greaterThanOrEqualTo(minimum),
              reason: name,
            );
          }
        });
      }
    }
  }
}
