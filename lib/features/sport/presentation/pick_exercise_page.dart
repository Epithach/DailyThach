import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/list_row.dart';
import '../../../core/widgets/segmented_control.dart';
import '../domain/exercise.dart';
import '../domain/exercise_catalog.dart';
import '../domain/exercise_type.dart';
import 'widgets/exercise_sheet.dart';

/// Choix de l'exo à ajouter, par type ou par recherche.
class PickExercisePage extends StatefulWidget {
  const PickExercisePage({this.initialType = ExerciseType.strength, super.key});

  final ExerciseType initialType;

  @override
  State<PickExercisePage> createState() => _PickExercisePageState();
}

class _PickExercisePageState extends State<PickExercisePage> {
  late ExerciseType _type = widget.initialType;
  String _query = '';

  Future<void> _pick(Exercise exercise) async {
    final added = await showAppSheet<bool>(
      context,
      (context) => ExerciseSheet(exercise),
    );
    if ((added ?? false) && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isSearching = _query.trim().isNotEmpty;
    final found = searchExercises(exerciseCatalog, _query);
    // Une recherche porte sur tous les types, sinon sur le type choisi.
    final types = isSearching ? ExerciseType.values : [_type];
    return AppPage(
      title: 'Ajouter un exo',
      children: [
        const SizedBox(height: 14),
        _SearchField(onChanged: (query) => setState(() => _query = query)),
        const SizedBox(height: 12),
        if (!isSearching)
          SegmentedControl(
            options: {for (final type in ExerciseType.values) type: type.label},
            selected: _type,
            onChanged: (type) => setState(() => _type = type),
          )
        else if (found.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'Aucun exo ne correspond à « ${_query.trim()} ».',
              style: AppText.body.copyWith(color: context.colors.muted),
            ),
          ),
        for (final type in types) ...[
          if (isSearching && found.any((exercise) => exercise.type == type))
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: SectionTitle(type.label),
            ),
          for (final exercise in found)
            if (exercise.type == type)
              ListRow(
                key: ValueKey(exercise.id),
                title: exercise.name,
                trailing: const Icon(LucideIcons.plus, size: 20),
                onTap: () => _pick(exercise),
              ),
        ],
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    onChanged: onChanged,
    textInputAction: TextInputAction.search,
    style: AppText.body,
    decoration: InputDecoration(
      hintText: 'Rechercher un exo',
      hintStyle: AppText.body.copyWith(color: context.colors.muted),
      prefixIcon: const Icon(LucideIcons.search, size: 20),
      filled: true,
      fillColor: context.colors.fill,
      contentPadding: const EdgeInsets.symmetric(vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(26),
        borderSide: BorderSide.none,
      ),
    ),
  );
}
