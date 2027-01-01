import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/time/today.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/load_error.dart';
import '../data/sport_repository.dart';
import '../domain/sport_goals.dart';
import '../sport_routes.dart';
import 'widgets/goal_field.dart';

/// Réglage des objectifs, valables dès aujourd'hui.
class GoalsPage extends ConsumerWidget {
  const GoalsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(sportDayProvider(ref.watch(todayProvider)));
    return AppPage(
      title: 'Mes objectifs',
      subtitle: 'Chaque jour, à partir d’aujourd’hui',
      children: switch (day) {
        AsyncError() => const [LoadError()],
        AsyncValue(:final value?) => [_GoalsForm(value.goals)],
        _ => const [],
      },
    );
  }
}

class _GoalsForm extends ConsumerStatefulWidget {
  const _GoalsForm(this.initial);

  final SportGoals initial;

  @override
  ConsumerState<_GoalsForm> createState() => _GoalsFormState();
}

class _GoalsFormState extends ConsumerState<_GoalsForm> {
  late final _steps = TextEditingController(text: '${widget.initial.steps}');
  String? _stepsError;

  @override
  void dispose() {
    _steps.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final steps = int.tryParse(_steps.text) ?? 0;
    if (steps == 0) {
      setState(() => _stepsError = 'L’objectif doit dépasser 0.');
      return;
    }
    await ref.read(goalsRepositoryProvider).save((
      from: ref.read(todayProvider),
      goals: SportGoals(steps: steps, minutes: widget.initial.minutes),
    ));
    if (mounted) context.go(SportPaths.home);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      GoalField(
        icon: LucideIcons.footprints,
        label: 'Pas',
        unit: 'pas',
        controller: _steps,
        step: 500,
        max: 99999,
        error: _stepsError,
        onChanged: () => setState(() => _stepsError = null),
      ),
      const SizedBox(height: 14),
      Text(
        'Les jours passés gardent leur objectif.',
        style: AppText.small.copyWith(color: context.colors.muted),
      ),
      const SizedBox(height: 18),
      PillButton(label: 'Enregistrer', onPressed: _submit),
    ],
  );
}
