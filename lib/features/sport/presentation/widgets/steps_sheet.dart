import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/day.dart';
import '../../../../core/time/today.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../data/sport_repository.dart';
import '../../domain/step_count.dart';

/// Saisie du total de pas d'un jour, aujourd'hui par défaut.
class StepsSheet extends ConsumerStatefulWidget {
  const StepsSheet({super.key});

  @override
  ConsumerState<StepsSheet> createState() => _StepsSheetState();
}

class _StepsSheetState extends ConsumerState<StepsSheet> {
  late Day _day = ref.read(todayProvider);
  late final _steps = TextEditingController(text: _savedSteps());
  String? _error;

  /// Total déjà saisi pour le jour choisi, vide s'il n'y en a pas.
  String _savedSteps() {
    final steps = ref.read(sportDayProvider(_day)).value?.steps ?? 0;
    return steps == 0 ? '' : '$steps';
  }

  @override
  void dispose() {
    _steps.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final steps = int.tryParse(_steps.text);
    if (steps == null) {
      setState(() => _error = 'Saisis un nombre de pas.');
      return;
    }
    await ref
        .read(stepsRepositoryProvider)
        .save(StepCount(day: _day, steps: steps));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    return AppSheet(
      title: 'Mes pas',
      actions: [PillButton(label: 'Enregistrer', onPressed: _submit)],
      children: [
        DateField(
          label: 'Jour',
          value: _day,
          text: _day.relativeLabel(today),
          firstDay: today.addMonths(-24),
          lastDay: today,
          onChanged: (day) => setState(() {
            _day = day;
            _error = null;
            _steps.text = _savedSteps();
          }),
        ),
        const SizedBox(height: 10),
        NumberField(
          label: 'Total du jour',
          controller: _steps,
          suffix: 'pas',
          large: true,
          autofocus: true,
          maxDigits: 6,
          error: _error,
          onChanged: (_) => setState(() => _error = null),
        ),
        const SizedBox(height: 12),
        Text(
          'Cette saisie remplace le total du jour. Change la date pour corriger '
          'un jour passé.',
          style: AppText.small.copyWith(color: context.colors.muted),
        ),
      ],
    );
  }
}
