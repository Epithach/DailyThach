import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/time/day.dart';
import '../../../core/time/today.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/buttons.dart';
import '../data/sport_repository.dart';
import '../domain/muscle.dart';
import '../domain/muscle_load.dart';
import 'body/body_map.dart';

/// Schéma du corps en grand, avec le détail du muscle touché.
class MusclesPage extends ConsumerStatefulWidget {
  const MusclesPage({super.key});

  @override
  ConsumerState<MusclesPage> createState() => _MusclesPageState();
}

class _MusclesPageState extends ConsumerState<MusclesPage> {
  Muscle? _selected;

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final day = ref.watch(sportDayProvider(today)).value;
    final loads = muscleLoads(day?.exercises ?? const []);
    // Le plus sollicité d'abord, et choisi tant que rien n'est touché.
    final worked = loads.keys.toList()
      ..sort((a, b) => loads[b]!.score.compareTo(loads[a]!.score));
    final selected = _selected ?? worked.firstOrNull;
    final muted = AppText.body.copyWith(color: context.colors.muted);
    return AppPage(
      title: 'Muscles travaillés',
      subtitle: today.longLabel.capitalized,
      children: [
        const SizedBox(height: 12),
        Row(
          children: [
            for (final side in ['Face', 'Dos'])
              Expanded(
                child: Text(side, textAlign: TextAlign.center, style: muted),
              ),
          ],
        ),
        const SizedBox(height: 6),
        BodyMap(
          loads: loads,
          onMuscleTap: (muscle) => setState(() => _selected = muscle),
        ),
        const SizedBox(height: 14),
        const LoadLegend(),
        const AppDivider(space: 22),
        if (selected == null)
          Text('Aucun muscle travaillé aujourd’hui.', style: muted)
        else
          _MuscleDetails(muscle: selected, load: loads[selected]),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final muscle in worked)
              SelectChip(
                label: muscle.label,
                dotColor: loads[muscle]!.level.color,
                selected: muscle == selected,
                onPressed: () => setState(() => _selected = muscle),
              ),
          ],
        ),
      ],
    );
  }
}

class _MuscleDetails extends StatelessWidget {
  const _MuscleDetails({required this.muscle, required this.load});

  final Muscle muscle;

  /// `null` si le muscle n'a pas travaillé aujourd'hui.
  final MuscleLoad? load;

  @override
  Widget build(BuildContext context) {
    final muted = AppText.body.copyWith(color: context.colors.muted);
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ColorDot(
                load?.level.color ?? context.colors.bodyMuscle,
                size: 14,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  muscle.label,
                  key: const Key('muscle-choisi'),
                  style: AppText.sheetTitle.copyWith(fontSize: 22),
                ),
              ),
              Text(load?.level.label ?? 'Au repos', style: muted),
            ],
          ),
          const SizedBox(height: 6),
          if (load == null)
            Text('Aucun exo ne l’a sollicité aujourd’hui.', style: muted)
          else
            for (final (:exercise, :isPrimary) in load!.sources)
              Text(
                '${exercise.name} · ${isPrimary ? 'principal' : 'secondaire'}',
                style: AppText.body,
              ),
        ],
      ),
    );
  }
}
