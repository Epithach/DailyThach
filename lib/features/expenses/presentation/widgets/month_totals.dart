import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money/money.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/day.dart';
import '../../data/movement_repository.dart';
import '../../domain/movement.dart';
import '../../expenses_routes.dart';

/// Total gagné et total dépensé du mois, côte à côte.
class MonthTotals extends ConsumerWidget {
  const MonthTotals({required this.month, super.key});

  final Month month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(monthSummaryProvider(month));
    return Row(
      children: [
        Expanded(
          child: _Total(
            label: 'Gagné',
            cents: summary.incomeCents,
            onTap: () =>
                context.go(ExpensesPaths.list(MovementType.income, month)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _Total(
            label: 'Dépensé',
            cents: summary.expenseCents,
            onTap: () =>
                context.go(ExpensesPaths.list(MovementType.expense, month)),
          ),
        ),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.cents, required this.onTap});

  final String label;
  final int cents;

  /// Ouvre le détail.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.muted;
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(label, style: AppText.small.copyWith(color: muted)),
                Icon(LucideIcons.chevronRight, size: 16, color: muted),
              ],
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatEuros(cents),
                style: AppText.title.copyWith(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
