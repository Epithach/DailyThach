import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/storage/new_id.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/today.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../data/sport_repository.dart';
import '../../domain/done_exercise.dart';
import '../../domain/exercise.dart';
import '../../domain/exercise_type.dart';
import '../../domain/kilos.dart';
import '../../domain/muscle.dart';

/// Saisie d'un exo fait aujourd'hui, ou modification de [initial].
/// Renvoie `true` une fois enregistré.
class ExerciseSheet extends ConsumerStatefulWidget {
  const ExerciseSheet(this.exercise, {super.key}) : initial = null;

  ExerciseSheet.edit(DoneExercise this.initial, {super.key})
    : exercise = initial.exercise;

  final Exercise exercise;
  final DoneExercise? initial;

  @override
  ConsumerState<ExerciseSheet> createState() => _ExerciseSheetState();
}

class _ExerciseSheetState extends ConsumerState<ExerciseSheet> {
  late final _minutes = _controller(widget.initial?.minutes);
  late final _sets = _controller(widget.initial?.sets);
  late final _reps = _controller(widget.initial?.reps);
  late final _load = TextEditingController(
    text: switch (widget.initial?.loadGrams) {
      final grams? => gramsToInput(grams),
      null => '',
    },
  );
  String? _minutesError;
  String? _loadError;

  static TextEditingController _controller(int? value) =>
      TextEditingController(text: value?.toString() ?? '');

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
            id: widget.initial?.id ?? newId(),
            day: widget.initial?.day ?? ref.read(todayProvider),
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

  Future<void> _delete(DoneExercise exercise) async {
    final repository = ref.read(doneExercisesRepositoryProvider);
    final confirmed = await confirmDeletion(
      context,
      title: 'Supprimer l’exo ?',
      message: '« ${exercise.name} » sera retiré de ta journée.',
    );
    if (!confirmed) return;
    await repository.delete(exercise.id);
    if (mounted) Navigator.of(context).pop(true);
  }

  static int? _positive(int? value) => value == 0 ? null : value;

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: widget.exercise.name,
      actions: [
        if (widget.initial case final initial?)
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: PillButton(
                  label: 'Supprimer',
                  icon: LucideIcons.trash2,
                  tone: ButtonTone.danger,
                  expand: true,
                  onPressed: () => _delete(initial),
                ),
              ),
              Expanded(
                child: PillButton(
                  label: 'Enregistrer',
                  expand: true,
                  onPressed: _submit,
                ),
              ),
            ],
          )
        else
          PillButton(label: 'Ajouter à ma journée', onPressed: _submit),
      ],
      children: [
        NumberField(
          label: 'Durée',
          controller: _minutes,
          suffix: 'min',
          large: true,
          autofocus: widget.initial == null,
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
        const SizedBox(height: 14),
        _Muscles(widget.exercise),
      ],
    );
  }
}

/// Rappel des muscles de l'exo.
class _Muscles extends StatelessWidget {
  const _Muscles(this.exercise);

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final isMobility = exercise.type == ExerciseType.mobility;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, muscles) in [
          (isMobility ? 'Étire surtout' : 'Principal', exercise.primary),
          (isMobility ? 'Étire aussi' : 'Secondaire', exercise.secondary),
        ])
          if (muscles.isNotEmpty)
            Text.rich(
              TextSpan(
                text: '$label : ',
                style: TextStyle(color: context.colors.muted),
                children: [
                  TextSpan(
                    text: musclesLabel(muscles).toLowerCase(),
                    style: TextStyle(color: context.colors.ink),
                  ),
                ],
              ),
              style: AppText.small,
            ),
      ],
    );
  }
}
