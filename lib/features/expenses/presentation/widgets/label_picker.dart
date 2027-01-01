import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/storage/new_id.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../data/label_repository.dart';
import '../../domain/label.dart';

/// Choix d'un ou plusieurs libellés, avec un bouton pour en créer un.
class LabelPicker extends ConsumerWidget {
  const LabelPicker({
    required this.selectedIds,
    required this.onChanged,
    super.key,
  });

  final Set<String> selectedIds;
  final ValueChanged<Set<String>> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = ref.watch(labelsProvider).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Libellés',
          style: AppText.caption.copyWith(color: context.colors.muted),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final label in labels)
              SelectChip(
                label: label.name,
                dotColor: TagColors.at(label.colorIndex),
                selected: selectedIds.contains(label.id),
                onPressed: () => onChanged(
                  selectedIds.contains(label.id)
                      ? selectedIds.difference({label.id})
                      : {...selectedIds, label.id},
                ),
              ),
            SelectChip(
              label: 'Créer',
              icon: LucideIcons.plus,
              selected: false,
              outlined: true,
              onPressed: () async {
                final id = await showAppSheet<String>(
                  context,
                  (context) => const _NewLabelSheet(),
                );
                // Un libellé créé ici est destiné au mouvement en cours.
                if (id != null) onChanged({...selectedIds, id});
              },
            ),
          ],
        ),
      ],
    );
  }
}

/// Renvoie l'identifiant du libellé créé.
class _NewLabelSheet extends ConsumerStatefulWidget {
  const _NewLabelSheet();

  @override
  ConsumerState<_NewLabelSheet> createState() => _NewLabelSheetState();
}

class _NewLabelSheetState extends ConsumerState<_NewLabelSheet> {
  final _name = TextEditingController();
  int _colorIndex = 0;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    final labels = ref.read(labelsProvider).value ?? const <Label>[];
    final exists = labels.any(
      (label) => label.name.toLowerCase() == name.toLowerCase(),
    );
    if (name.isEmpty || exists) {
      setState(
        () => _error = exists ? 'Ce libellé existe déjà.' : 'Saisis un nom.',
      );
      return;
    }
    final label = Label(id: newId(), name: name, colorIndex: _colorIndex);
    await ref.read(labelRepositoryProvider).save(label);
    if (mounted) Navigator.of(context).pop(label.id);
  }

  @override
  Widget build(BuildContext context) => AppSheet(
    title: 'Nouveau libellé',
    actions: [PillButton(label: 'Créer le libellé', onPressed: _submit)],
    children: [
      AppTextField(
        label: 'Nom',
        controller: _name,
        autofocus: true,
        error: _error,
        onChanged: (_) => setState(() => _error = null),
      ),
      const SizedBox(height: 14),
      Text(
        'Couleur',
        style: AppText.caption.copyWith(color: context.colors.muted),
      ),
      const SizedBox(height: 8),
      ColorPickerRow(
        colors: TagColors.all,
        names: TagColors.names,
        selected: _colorIndex,
        onSelected: (index) => setState(() => _colorIndex = index),
      ),
    ],
  );
}
