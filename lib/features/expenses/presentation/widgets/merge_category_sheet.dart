import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/check_mark.dart';
import '../../../../core/widgets/list_row.dart';
import '../../data/category_repository.dart';
import '../../domain/category.dart';
import '../category_icons.dart';

/// Choisit la catégorie qui reçoit les mouvements de [source].
/// Renvoie `true` si la fusion a eu lieu.
class MergeCategorySheet extends ConsumerStatefulWidget {
  const MergeCategorySheet({required this.source, super.key});

  final CategoryNode source;

  @override
  ConsumerState<MergeCategorySheet> createState() => _MergeCategorySheetState();
}

class _MergeCategorySheetState extends ConsumerState<MergeCategorySheet> {
  Category? _target;

  Future<void> _merge() async {
    await ref
        .read(categoryRepositoryProvider)
        .merge(source: widget.source.category, target: _target!);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final source = widget.source.category;
    final usage = ref.watch(categoryUsageProvider(widget.source));
    final others = ref
        .watch(categoryTreeProvider(source.type))
        .where((node) => node.category.id != source.id);
    return AppSheet(
      title: 'Fusionner ${source.name}',
      actions: [
        PillButton(
          label: _target == null
              ? 'Choisis une catégorie'
              : 'Fusionner avec ${_target!.name}',
          onPressed: _target == null ? null : _merge,
        ),
      ],
      children: [
        Text(
          '${source.name} disparaît. La catégorie choisie reçoit ses '
          'sous-catégories et ses mouvements '
          '(${countLabel(usage, 'mouvement')}).',
          style: AppText.small.copyWith(color: context.colors.muted),
        ),
        for (final (:category, children: _) in others)
          ListRow(
            leading: Icon(
              categoryIcon(category.icon),
              size: 22,
              color: TagColors.at(category.colorIndex),
            ),
            title: category.name,
            trailing: CheckMark(checked: category.id == _target?.id),
            onTap: () => setState(() => _target = category),
          ),
      ],
    );
  }
}
