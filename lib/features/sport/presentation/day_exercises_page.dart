import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/time/day.dart';
import '../../../core/time/today.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/widgets/progress.dart';
import '../data/sport_repository.dart';
import '../domain/exercise_type.dart';
import '../domain/sport_day.dart';
import '../sport_routes.dart';
import 'sport_texts.dart';
import 'widgets/big_value.dart';
import 'widgets/exercise_row.dart';

/// Exos du jour d'un seul type.
class DayExercisesPage extends ConsumerWidget {
  const DayExercisesPage({required this.type, super.key});

  final ExerciseType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    return AppPage(
      title: type.label,
      subtitle: today.longLabel.capitalized,
      children: switch (ref.watch(sportDayProvider(today))) {
        AsyncError() => const [LoadError()],
        AsyncValue(:final value?) => [
          ..._content(value),
          const SizedBox(height: 20),
          PillButton(
            label: 'Ajouter un exo',
            icon: LucideIcons.plus,
            onPressed: () => context.push(SportPaths.add(type)),
          ),
        ],
        _ => const [],
      },
    );
  }

  List<Widget> _content(SportDay day) {
    final goal = day.goals.minutesFor(type);
    final left = day.minutesLeft(type);
    final exercises = day.exercisesOf(type);
    return [
      const SizedBox(height: 20),
      BigValue(
        value: '${day.minutesDone(type)} min',
        details: switch ((goal, left)) {
          (0, _) => 'rien à faire aujourd’hui',
          (_, 0) => 'objectif de $goal min atteint',
          _ => 'encore $left min sur $goal',
        },
      ),
      const SizedBox(height: 12),
      if (goal > 0) ThinProgressBar(value: day.progressOf(type)),
      const SizedBox(height: 12),
      if (exercises.isEmpty)
        EmptyState(
          icon: type.icon,
          title: 'Aucun exo pour l’instant',
          message: 'Les exos que tu ajoutes aujourd’hui apparaîtront ici.',
        )
      else
        for (final exercise in exercises)
          ExerciseRow(exercise, key: ValueKey(exercise.id)),
    ];
  }
}
