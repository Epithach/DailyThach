import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/today.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/progress.dart';
import '../../../sport/data/sport_repository.dart';
import '../../../sport/domain/exercise_type.dart';
import '../../../sport/domain/sport_day.dart';
import '../../../sport/sport_routes.dart';
import 'home_block.dart';

/// Sport qu'il reste à faire aujourd'hui.
class SportBlock extends ConsumerWidget {
  const SportBlock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(sportDayProvider(ref.watch(todayProvider)));
    final hasStarted = ref.watch(hasSportDataProvider);
    return switch (day) {
      AsyncValue(:final value?) when hasStarted => _Remaining(value),
      // Évite d'afficher le bloc vide pendant la lecture de la base.
      AsyncLoading() => const SizedBox(height: 145),
      _ => EmptyHomeBlock(
        icon: LucideIcons.dumbbell,
        title: 'Sport restant',
        message: 'Choisis ton nombre de pas et la durée de tes exos.',
        actionLabel: 'Commencer le sport',
        onStart: () => context.go(SportPaths.home),
      ),
    };
  }
}

class _Remaining extends StatelessWidget {
  const _Remaining(this.day);

  final SportDay day;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionTitle(
        day.isComplete ? 'Journée de sport complète' : 'Sport restant',
        trailing: Icon(
          LucideIcons.chevronRight,
          size: 20,
          color: context.colors.muted,
        ),
      ),
      SizedBox(height: HomeBlock.isCompact(context) ? 10 : 18),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _Item(
              icon: LucideIcons.footprints,
              progress: day.stepsProgress,
              value: formatInt(day.stepsLeft),
              label: 'pas',
            ),
          ),
          for (final type in day.activeTypes)
            Expanded(
              child: _Item(
                icon: _icons[type]!,
                progress: day.progressOf(type),
                value: day.progressOf(type) == 1
                    ? 'Fait'
                    : '${day.minutesLeft(type)} min',
                label: type.label.toLowerCase(),
              ),
            ),
        ],
      ),
    ],
  );

  static const _icons = {
    ExerciseType.strength: LucideIcons.dumbbell,
    ExerciseType.mobility: LucideIcons.personStanding,
    ExerciseType.cardio: LucideIcons.heartPulse,
  };
}

/// Anneau de progression, avec ce qu'il reste à faire en dessous.
class _Item extends StatelessWidget {
  const _Item({
    required this.icon,
    required this.progress,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final double progress;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      children: [
        ProgressRing(
          value: progress,
          child: Icon(progress == 1 ? LucideIcons.check : icon, size: 22),
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, maxLines: 1, style: AppText.heading),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: AppText.caption.copyWith(color: context.colors.muted),
          ),
        ),
      ],
    ),
  );
}
