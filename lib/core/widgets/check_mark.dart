import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Rond à cocher, vide ou plein.
class CheckMark extends StatelessWidget {
  const CheckMark({required this.checked, this.color, super.key});

  final bool checked;

  /// Fond une fois coché. Par défaut, la couleur du texte.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fill = color ?? colors.ink;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: checked ? fill : Colors.transparent,
        border: Border.all(color: checked ? fill : colors.muted, width: 1.5),
      ),
      child: checked
          ? Icon(LucideIcons.check, size: 15, color: colors.background)
          : null,
    );
  }
}
