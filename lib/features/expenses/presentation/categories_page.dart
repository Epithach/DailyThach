import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/list_row.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/widgets/segmented_control.dart';
import '../data/category_repository.dart';
import '../domain/category.dart';
import '../domain/movement.dart';
import 'category_icons.dart';
import 'widgets/category_form_sheet.dart';

/// Liste des catégories, à modifier et à réordonner.
class CategoriesPage extends ConsumerStatefulWidget {
  const CategoriesPage({super.key});

  @override
  ConsumerState<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends ConsumerState<CategoriesPage> {
  MovementType _type = MovementType.expense;

  void _open([CategoryNode? node]) => showAppSheet<void>(
    context,
    (context) => CategoryFormSheet(type: _type, node: node),
  );

  void _reorder(List<CategoryNode> nodes, int from, int to) {
    final categories = [for (final node in nodes) node.category];
    categories.insert(to, categories.removeAt(from));
    ref.read(categoryRepositoryProvider).reorder(categories);
  }

  @override
  Widget build(BuildContext context) {
    final nodes = ref.watch(categoryTreeProvider(_type));
    return AppPage(
      title: 'Catégories',
      actions: [
        CircleButton(
          icon: LucideIcons.plus,
          label: 'Ajouter une catégorie',
          tone: ButtonTone.primary,
          onPressed: _open,
        ),
      ],
      children: ref.watch(categoriesProvider).hasError
          ? const [LoadError()]
          : [
              const SizedBox(height: 16),
              SegmentedControl(
                options: const {
                  MovementType.expense: 'Dépenses',
                  MovementType.income: 'Rentrées',
                },
                selected: _type,
                onChanged: (type) => setState(() => _type = type),
              ),
              const SizedBox(height: 8),
              if (nodes.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    'Aucune catégorie.',
                    style: AppText.small.copyWith(color: context.colors.muted),
                  ),
                ),
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                buildDefaultDragHandles: false,
                itemCount: nodes.length,
                onReorderItem: (from, to) => _reorder(nodes, from, to),
                itemBuilder: (context, index) {
                  final node = nodes[index];
                  return _CategoryRow(
                    key: ValueKey(node.category.id),
                    node: node,
                    index: index,
                    onTap: () => _open(node),
                  );
                },
              ),
            ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.node,
    required this.index,
    required this.onTap,
    super.key,
  });

  final CategoryNode node;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: ListRow(
      leading: Icon(
        categoryIcon(node.category.icon),
        size: 22,
        color: TagColors.at(node.category.colorIndex),
      ),
      title: node.category.name,
      subtitle: node.children.isEmpty
          ? 'Aucune sous-catégorie'
          : node.children.map((child) => child.name).join(', '),
      trailing: ReorderableDragStartListener(
        index: index,
        child: Semantics(
          label: 'Déplacer ${node.category.name}',
          child: const SizedBox.square(
            dimension: 44,
            child: Icon(LucideIcons.gripVertical, size: 20),
          ),
        ),
      ),
      onTap: onTap,
    ),
  );
}
