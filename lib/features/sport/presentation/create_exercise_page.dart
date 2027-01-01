import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/storage/new_id.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/segmented_control.dart';
import '../data/exercise_repository.dart';
import '../domain/exercise.dart';
import '../domain/exercise_type.dart';
import '../domain/muscle.dart';

/// Création d'un exo. Renvoie l'exo créé à la page précédente.
class CreateExercisePage extends ConsumerStatefulWidget {
  const CreateExercisePage({required this.initialType, super.key});

  final ExerciseType initialType;

  @override
  ConsumerState<CreateExercisePage> createState() => _CreateExercisePageState();
}

class _CreateExercisePageState extends ConsumerState<CreateExercisePage> {
  final _name = TextEditingController();
  late ExerciseType _type = widget.initialType;
  final _primary = <Muscle>{};
  final _secondary = <Muscle>{};
  String? _nameError;
  String? _musclesError;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Rien, puis secondaire, puis principal, puis rien.
  void _cycle(Muscle muscle) => setState(() {
    _musclesError = null;
    if (_secondary.remove(muscle)) {
      _primary.add(muscle);
    } else if (!_primary.remove(muscle)) {
      _secondary.add(muscle);
    }
  });

  Future<void> _submit() async {
    final name = _name.text.trim();
    final exists = ref
        .read(exercisesProvider)
        .any((exercise) => exercise.name.toLowerCase() == name.toLowerCase());
    setState(() {
      _nameError = switch ((name.isEmpty, exists)) {
        (true, _) => 'Saisis un nom.',
        (_, true) => 'Cet exo existe déjà.',
        _ => null,
      };
      _musclesError = _primary.isEmpty && _secondary.isEmpty
          ? 'Choisis au moins un muscle.'
          : null;
    });
    if (_nameError != null || _musclesError != null) return;
    final exercise = Exercise(
      id: newId(),
      name: name,
      type: _type,
      primary: {..._primary},
      secondary: {..._secondary},
    );
    await ref.read(customExercisesRepositoryProvider).save(exercise);
    if (mounted) Navigator.of(context).pop(exercise);
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppText.small.copyWith(color: context.colors.muted);
    return AppPage(
      title: 'Créer mon exo',
      children: [
        const SizedBox(height: 14),
        SegmentedControl(
          options: {for (final type in ExerciseType.values) type: type.label},
          selected: _type,
          onChanged: (type) => setState(() => _type = type),
        ),
        const SizedBox(height: 14),
        AppTextField(
          label: 'Nom',
          controller: _name,
          error: _nameError,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() => _nameError = null),
        ),
        const SizedBox(height: 18),
        SectionTitle(
          _type == ExerciseType.mobility
              ? 'Muscles étirés'
              : 'Muscles travaillés',
        ),
        const SizedBox(height: 2),
        Text('Un appui : secondaire. Deux appuis : principal.', style: muted),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final muscle in Muscle.values)
              Semantics(
                value: _primary.contains(muscle)
                    ? 'principal'
                    : (_secondary.contains(muscle) ? 'secondaire' : null),
                child: SelectChip(
                  label: muscle.label,
                  selected: _primary.contains(muscle),
                  outlined: _secondary.contains(muscle),
                  onPressed: () => _cycle(muscle),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          spacing: 6,
          children: [
            ColorDot(context.colors.ink, size: 12),
            const Text('Principal', style: AppText.small),
            const SizedBox(width: 10),
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: context.colors.ink, width: 1.2),
              ),
            ),
            const Text('Secondaire', style: AppText.small),
          ],
        ),
        if (_musclesError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(
              liveRegion: true,
              child: Text(
                _musclesError!,
                style: AppText.small.copyWith(color: context.colors.danger),
              ),
            ),
          ),
        const SizedBox(height: 18),
        PillButton(label: 'Créer l’exo', onPressed: _submit),
      ],
    );
  }
}
