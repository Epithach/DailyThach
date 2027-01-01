import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money/money.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/day.dart';
import '../../../../core/time/today.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/buttons.dart';
import '../../data/savings_goal_repository.dart';
import '../../domain/month_budget.dart';
import 'savings_goal_sheet.dart';

/// Reste à dépenser pour tenir l'objectif, ou bilan d'un mois terminé.
class SavingsGoalRow extends ConsumerWidget {
  const SavingsGoalRow({required this.month, super.key});

  final Month month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(savingsGoalProvider(month));
    final isPast = !month.contains(ref.watch(todayProvider));
    void openSheet() => showAppSheet<void>(
      context,
      (context) => SavingsGoalSheet(month: month),
    );
    if (goal == null) {
      // Un objectif n'a plus de sens une fois le mois terminé.
      return isPast
          ? const SizedBox.shrink()
          : Align(
              alignment: Alignment.centerLeft,
              child: SelectChip(
                label: 'Fixer un objectif d’économie',
                icon: LucideIcons.target,
                selected: false,
                onPressed: openSheet,
              ),
            );
    }

    final budget = ref.watch(monthBudgetProvider(month));
    final isHeld = budget.availableCents >= 0;
    final colors = context.colors;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: switch ((isPast, isHeld)) {
                        (true, true) => 'Objectif tenu',
                        (true, false) => 'Objectif manqué',
                        (false, true) => 'Reste à dépenser ',
                        (false, false) => 'Objectif dépassé de ',
                      },
                    ),
                    if (!isPast)
                      TextSpan(
                        text: formatEuros(budget.availableCents.abs()),
                        style: TextStyle(
                          color: isHeld ? colors.accent : colors.danger,
                        ),
                      ),
                  ],
                ),
                key: const Key('reste-a-depenser'),
                style: AppText.strong.copyWith(
                  color: isPast
                      ? (isHeld ? colors.success : colors.danger)
                      : null,
                ),
              ),
              Text(
                isPast ? _pastDetails(budget) : _currentDetails(budget),
                style: AppText.small.copyWith(color: colors.muted),
              ),
            ],
          ),
        ),
        if (!isPast) ...[
          const SizedBox(width: 12),
          CircleButton(
            icon: LucideIcons.pencil,
            label: 'Modifier l’objectif',
            onPressed: openSheet,
          ),
        ],
      ],
    );
  }
}

String _pastDetails(MonthBudget budget) {
  final balance = budget.summary.balanceCents;
  return '${formatEuros(balance < 0 ? 0 : balance)} gardés, pour un objectif '
      'de ${formatEurosShort(budget.goalCents)}';
}

String _currentDetails(MonthBudget budget) {
  final parts = [
    '${formatEurosShort(budget.goalCents)} d’économies',
    if (budget.upcoming.expenseCents > 0)
      '${formatEurosShort(budget.upcoming.expenseCents)} de mensualités à venir',
  ];
  final income = budget.upcoming.incomeCents;
  return 'Après ${parts.join(' et ')}'
      '${income > 0 ? ', avec ${formatEurosShort(income)} de rentrées à venir' : ''}';
}
