import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/time/day.dart';
import '../../../core/time/today.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/load_error.dart';
import '../data/sport_repository.dart';
import '../domain/exercise_type.dart';
import '../domain/sport_day.dart';
import '../sport_routes.dart';
import 'widgets/exercise_row.dart';
import 'widgets/muscles_section.dart';
import 'widgets/steps_summary.dart';
import 'widgets/type_row.dart';
import 'widgets/weight_section.dart';

/// Journée de sport : pas, renforcement, mobilité et cardio.
class SportPage extends ConsumerWidget {
  const SportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    return AppPage(
      title: 'Sport',
      subtitle: today.longLabel.capitalized,
      actions: [
        CircleButton(
          icon: LucideIcons.slidersHorizontal,
          label: 'Mes objectifs',
          onPressed: () => context.go(SportPaths.goals),
        ),
        CircleButton(
          icon: LucideIcons.plus,
          label: 'Ajouter un exo',
          tone: ButtonTone.primary,
          onPressed: () => context.push(SportPaths.add()),
        ),
      ],
      children: switch (ref.watch(sportDayProvider(today))) {
        AsyncError() => const [LoadError()],
        AsyncValue(:final value?) => _content(value),
        _ => const [],
      },
    );
  }

  List<Widget> _content(SportDay day) => [
    const SizedBox(height: 20),
    StepsSummary(day),
    for (final type in ExerciseType.values) TypeRow(type: type, day: day),
    if (day.isComplete) const _CompleteDay(),
    const AppDivider(space: 20),
    MusclesSection(day),
    if (day.exercises.isNotEmpty) ...[
      const AppDivider(space: 20),
      const SectionTitle('Exos du jour'),
      for (final exercise in day.exercises)
        ExerciseRow(exercise, key: ValueKey(exercise.id)),
    ],
    const SizedBox(height: 20),
    const WeightSection(),
  ];
}

class _CompleteDay extends StatelessWidget {
  const _CompleteDay();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: Semantics(
      liveRegion: true,
      child: Row(
        children: [
          Icon(
            LucideIcons.circleCheck,
            size: 22,
            color: context.colors.success,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text('Journée de sport complète', style: AppText.strong),
          ),
        ],
      ),
    ),
  );
}
