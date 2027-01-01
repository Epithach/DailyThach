import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money/money.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/list_row.dart';
import '../../data/category_repository.dart';
import '../../domain/movement.dart';
import '../category_icons.dart';

/// Une ligne du détail : titre, bénéficiaire, descriptif et montant.
class MovementRow extends ConsumerWidget {
  const MovementRow({required this.movement, this.onTap, super.key});

  final Movement movement;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(categoryByIdProvider(movement.categoryId));
    return ListRow(
      leading: Icon(categoryIcon(category?.icon), size: 22),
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
    );
  }
}
