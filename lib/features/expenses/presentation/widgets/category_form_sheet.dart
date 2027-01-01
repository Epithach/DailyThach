import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/storage/new_id.dart';
import '../../../../core/text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../data/category_repository.dart';
import '../../domain/category.dart';
import '../../domain/movement.dart';
import '../category_icons.dart';
import 'merge_category_sheet.dart';
import 'name_sheet.dart';

/// Crée ou modifie une catégorie et ses sous-catégories.
class CategoryFormSheet extends ConsumerStatefulWidget {
  const CategoryFormSheet({required this.type, this.node, super.key});

  final MovementType type;

  /// Catégorie à modifier, ou `null` pour en créer une.
  final CategoryNode? node;

  @override
  ConsumerState<CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends ConsumerState<CategoryFormSheet> {
  late final Category? _initial = widget.node?.category;
  late final _name = TextEditingController(text: _initial?.name);
  late String _icon = _initial?.icon ?? categoryIcons.keys.first;
  late int _colorIndex = _initial?.colorIndex ?? 0;
  late final List<Category> _children = [...?widget.node?.children];
  bool _submitted = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? get _nameError =>
      _submitted && _name.text.trim().isEmpty ? 'Saisis un nom.' : null;

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (_nameError != null) return;
    final category = Category(
      id: _initial?.id ?? newId(),
      name: _name.text.trim(),
      icon: _icon,
      colorIndex: _colorIndex,
      type: widget.type,
      position:
          _initial?.position ??
          ref.read(categoryTreeProvider(widget.type)).length,
    );
    await ref.read(categoryRepositoryProvider).save(category, _children);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _editChild([int? index]) async {
    final name = await showNameSheet(
      context,
      title: index == null ? 'Nouvelle sous-catégorie' : 'Renommer',
      initial: index == null ? null : _children[index].name,
    );
    if (name == null) return;
    setState(() {
      if (index == null) {
        _children.add(
          Category(
            id: newId(),
            name: name,
            icon: _icon,
            colorIndex: _colorIndex,
            type: widget.type,
          ),
        );
      } else {
        _children[index] = _children[index].copyWith(name: name);
      }
    });
  }

  Future<void> _delete() async {
    final usage = ref.read(categoryUsageProvider(widget.node!));
    final confirmed = await confirmDeletion(
      context,
      title: 'Supprimer ${_initial!.name} ?',
      message: usage == 0
          ? 'Aucun mouvement ne l’utilise.'
          : '${countLabel(usage, 'mouvement')} sans catégorie après la '
                'suppression. Pour les garder classés, utilise « Fusionner ».',
    );
    if (!confirmed) return;
    await ref.read(categoryRepositoryProvider).delete(_initial);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _merge() async {
    final merged = await showAppSheet<bool>(
      context,
      (context) => MergeCategorySheet(source: widget.node!),
    );
    if ((merged ?? false) && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final label = AppText.caption.copyWith(color: context.colors.muted);
    final canMerge = ref.watch(categoryTreeProvider(widget.type)).length > 1;
    return AppSheet(
      title: _initial == null ? 'Nouvelle catégorie' : 'Modifier la catégorie',
      actions: [
        if (_initial != null)
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: PillButton(
                  label: 'Fusionner',
                  icon: LucideIcons.merge,
                  tone: ButtonTone.soft,
                  expand: true,
                  onPressed: canMerge ? _merge : null,
                ),
              ),
              Expanded(
                child: PillButton(
                  label: 'Supprimer',
                  icon: LucideIcons.trash2,
                  tone: ButtonTone.danger,
                  expand: true,
                  onPressed: _delete,
                ),
              ),
            ],
          ),
        PillButton(
          label: _initial == null ? 'Créer la catégorie' : 'Enregistrer',
          onPressed: _submit,
        ),
      ],
      children: [
        AppTextField(
          label: 'Nom',
          controller: _name,
          autofocus: _initial == null,
          error: _nameError,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 14),
        Text('Icône', style: label),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final MapEntry(key: key, value: icon) in categoryIcons.entries)
              Semantics(
                selected: key == _icon,
                child: CircleButton(
                  key: ValueKey('icone-$key'),
                  icon: icon,
                  label: 'Icône $key',
                  size: 44,
                  tone: key == _icon ? ButtonTone.primary : ButtonTone.soft,
                  onPressed: () => setState(() => _icon = key),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Text('Couleur', style: label),
        const SizedBox(height: 8),
        ColorPickerRow(
          colors: TagColors.all,
          names: TagColors.names,
          selected: _colorIndex,
          onSelected: (index) => setState(() => _colorIndex = index),
        ),
        const SizedBox(height: 14),
        Text('Sous-catégories', style: label),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (index, child) in _children.indexed)
              InputChip(
                label: Text(child.name),
                onPressed: () => _editChild(index),
                onDeleted: () => setState(() => _children.removeAt(index)),
                deleteIcon: const Icon(LucideIcons.x, size: 16),
                deleteButtonTooltipMessage: 'Retirer ${child.name}',
                backgroundColor: context.colors.fill,
                shape: const StadiumBorder(),
                side: BorderSide.none,
                labelStyle: AppText.small.copyWith(
                  fontFamily: 'Geist',
                  fontSize: 15,
                  color: context.colors.ink,
                ),
              ),
            SelectChip(
              label: 'Ajouter',
              icon: LucideIcons.plus,
              selected: false,
              outlined: true,
              onPressed: _editChild,
            ),
          ],
        ),
      ],
    );
  }
}
