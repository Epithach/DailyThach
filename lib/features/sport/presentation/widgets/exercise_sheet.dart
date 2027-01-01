import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/storage/new_id.dart';
import '../../../../core/time/today.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../data/sport_repository.dart';
import '../../domain/done_exercise.dart';
import '../../domain/exercise.dart';
import '../../domain/exercise_type.dart';
import '../../domain/kilos.dart';

/// Saisie d'un exo fait aujourd'hui. Renvoie `true` une fois enregistré.
class ExerciseSheet extends ConsumerStatefulWidget {
  const ExerciseSheet(this.exercise, {super.key});

  final Exercise exercise;

  @override
  ConsumerState<ExerciseSheet> createState() => _ExerciseSheetState();
}

class _ExerciseSheetState extends ConsumerState<ExerciseSheet> {
  final _minutes = TextEditingController();
  final _sets = TextEditingController();
  final _reps = TextEditingController();
  final _load = TextEditingController();
  String? _minutesError;
  String? _loadError;

  @override
  void dispose() {
    for (final controller in [_minutes, _sets, _reps, _load]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final minutes = int.tryParse(_minutes.text) ?? 0;
    final load = parseKilos(_load.text);
    setState(() {
      _minutesError = minutes == 0 ? 'Saisis une durée.' : null;
      _loadError = _load.text.isNotEmpty && load == null ? 'Invalide' : null;
    });
    if (_minutesError != null || _loadError != null) return;
    await ref
        .read(doneExercisesRepositoryProvider)
        .save(
          DoneExercise(
            id: newId(),
            day: ref.read(todayProvider),
            exercise: widget.exercise,
            minutes: minutes,
            // Un zéro saisi revient à ne rien saisir.
            sets: _positive(int.tryParse(_sets.text)),
            reps: _positive(int.tryParse(_reps.text)),
            loadGrams: _positive(load),
          ),
        );
    if (mounted) Navigator.of(context).pop(true);
  }

  static int? _positive(int? value) => value == 0 ? null : value;

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: widget.exercise.name,
      actions: [PillButton(label: 'Ajouter à ma journée', onPressed: _submit)],
      children: [
        NumberField(
          label: 'Durée',
          controller: _minutes,
          suffix: 'min',
          large: true,
          autofocus: true,
          maxDigits: 3,
          error: _minutesError,
          onChanged: (_) => setState(() => _minutesError = null),
        ),
        if (widget.exercise.type == ExerciseType.strength) ...[
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Expanded(
                child: NumberField(
                  label: 'Séries',
                  controller: _sets,
                  maxDigits: 2,
                ),
              ),
              Expanded(
                child: NumberField(
                  label: 'Répétitions',
                  controller: _reps,
                  maxDigits: 3,
                ),
              ),
              Expanded(
                child: AppTextField(
                  label: 'Charge',
                  controller: _load,
                  suffix: 'kg',
                  hint: '0',
                  error: _loadError,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
                    LengthLimitingTextInputFormatter(6),
                  ],
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => setState(() => _loadError = null),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
