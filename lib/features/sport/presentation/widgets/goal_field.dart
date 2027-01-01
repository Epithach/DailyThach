import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/buttons.dart';

/// Objectif réglable au clavier ou avec les boutons − et +.
class GoalField extends StatelessWidget {
  const GoalField({
    required this.icon,
    required this.label,
    required this.unit,
    required this.controller,
    required this.step,
    required this.max,
    this.error,
    this.onChanged,
    super.key,
  });

  final IconData icon;
  final String label;
  final String unit;
  final TextEditingController controller;

  /// Écart d'un appui sur − ou +.
  final int step;

  /// Valeur la plus haute avec le bouton +.
  final int max;
  final String? error;
  final VoidCallback? onChanged;

  void _add(int delta) {
    final next = (int.tryParse(controller.text) ?? 0) + delta;
    controller.text = '${next.clamp(0, max)}';
    onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 22),
              const SizedBox(width: 10),
              Text(label, style: AppText.strong),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              IntrinsicWidth(
                child: Semantics(
                  label: '$label, $unit',
                  child: TextField(
                    key: Key('objectif-$label'),
                    controller: controller,
                    style: AppText.number,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter('$max'.length),
                    ],
                    onChanged: (_) => onChanged?.call(),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      hintText: '0',
                      hintStyle: AppText.number.copyWith(color: colors.muted),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  unit,
                  style: AppText.body.copyWith(color: colors.muted),
                ),
              ),
              CircleButton(
                icon: LucideIcons.minus,
                label: '$label : moins',
                onPressed: () => _add(-step),
              ),
              const SizedBox(width: 8),
              CircleButton(
                icon: LucideIcons.plus,
                label: '$label : plus',
                onPressed: () => _add(step),
              ),
            ],
          ),
          if (error != null)
            Semantics(
              liveRegion: true,
              child: Text(
                error!,
                style: AppText.caption.copyWith(color: colors.danger),
              ),
            ),
        ],
      ),
    );
  }
}
