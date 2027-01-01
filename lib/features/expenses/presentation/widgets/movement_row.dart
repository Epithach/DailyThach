import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money/money.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/check_mark.dart';
import '../../../../core/widgets/list_row.dart';
import '../../data/category_repository.dart';
import '../../domain/movement.dart';
import '../category_icons.dart';

/// Une ligne du détail : titre, bénéficiaire, descriptif et montant.
class MovementRow extends ConsumerWidget {
  const MovementRow({
    required this.movement,
    this.selected,
    this.onTap,
    this.onLongPress,
    super.key,
  });

  final Movement movement;

  /// `null` hors du mode sélection.
  final bool? selected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(categoryByIdProvider(movement.categoryId));
    return Semantics(
      selected: selected,
      child: ListRow(
        leading: switch (selected) {
          null => Icon(categoryIcon(category?.icon), size: 22),
          final checked => CheckMark(
            checked: checked,
            color: context.colors.accent,
          ),
        },
        title: movement.title,
        subtitle: [
          movement.counterparty,
          movement.note,
        ].where((text) => text.isNotEmpty).join(' · '),
        trailing: Text(
          formatEuros(movement.signedCents, withSign: true),
          style: AppText.body.copyWith(fontWeight: FontWeight.w500),
        ),
        onTap: onTap,
        onLongPress: onLongPress,
      ),
    );
  }
}
