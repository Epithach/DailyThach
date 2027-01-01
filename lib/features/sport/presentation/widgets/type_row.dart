import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/progress.dart';
import '../../domain/exercise_type.dart';
import '../../domain/sport_day.dart';
import '../../sport_routes.dart';
import '../sport_texts.dart';

/// Loader d'un type d'exo. Ouvre les exos du jour.
class TypeRow extends StatelessWidget {
  const TypeRow({required this.type, required this.day, super.key});

  final ExerciseType type;
  final SportDay day;

  @override
  Widget build(BuildContext context) {
    final isActive = day.activeTypes.contains(type);
    return MergeSemantics(
      child: InkWell(
        onTap: () => context.go(SportPaths.exercises(type)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Text(type.label, style: AppText.strong),
                  if (isActive && day.progressOf(type) == 1)
                    const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Icon(
                        LucideIcons.check,
                        size: 17,
                        semanticLabel: 'terminé',
                      ),
                    ),
                  Expanded(
                    child: Text(
                      day.minutesLabel(type),
                      textAlign: TextAlign.end,
                      style: AppText.body.copyWith(color: context.colors.muted),
                    ),
                  ),
                ],
              ),
              if (isActive) ...[
                const SizedBox(height: 8),
                ThinProgressBar(
                  value: day.progressOf(type),
                  color: context.colors.ink,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
