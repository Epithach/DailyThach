import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/exercise_type.dart';
import '../../domain/sport_day.dart';
import '../../sport_routes.dart';
import '../sport_texts.dart';

/// Durée faite et durée à faire d'un type d'exo. Ouvre les exos du jour.
class TypeRow extends StatelessWidget {
  const TypeRow({required this.type, required this.day, super.key});

  final ExerciseType type;
  final SportDay day;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: () => context.go(SportPaths.exercises(type)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Expanded(child: Text(type.label, style: AppText.strong)),
            Text(
              day.minutesLabel(type),
              style: AppText.body.copyWith(color: context.colors.muted),
            ),
          ],
        ),
      ),
    ),
  );
}
