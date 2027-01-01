import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money/money.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/day.dart';
import '../../../../core/time/today.dart';
import '../../../../core/widgets/progress.dart';
import '../../../expenses/data/movement_repository.dart';
import '../../../expenses/data/savings_goal_repository.dart';
import '../../../expenses/domain/month_budget.dart';
import '../../../expenses/expenses_routes.dart';
import 'home_block.dart';

/// Argent encore disponible ce mois-ci.
class MoneyBlock extends ConsumerWidget {
  const MoneyBlock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = Month.of(ref.watch(todayProvider));
    final budget = ref.watch(monthBudgetProvider(month));
    if (!budget.isEmpty) return _Budget(budget);
    // Évite d'afficher le bloc vide pendant la lecture de la base.
    if (ref.watch(movementsProvider).isLoading) {
      return const SizedBox(height: 150);
    }
    return EmptyHomeBlock(
      icon: LucideIcons.wallet,
      title: 'Argent disponible',
      message:
          'Ajoute ton salaire pour voir combien tu peux dépenser ce mois-ci.',
      actionLabel: 'Ajouter une rentrée',
      onStart: () => context.go(ExpensesPaths.home),
    );
  }
}

class _Budget extends StatelessWidget {
  const _Budget(this.budget);

  final MonthBudget budget;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isOver = budget.availableCents < 0;
    final muted = AppText.small.copyWith(color: colors.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formatEuros(budget.availableCents),
            key: const Key('montant-disponible'),
            maxLines: 1,
            style: AppText.display.copyWith(
              color: isOver ? colors.danger : null,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(switch ((isOver, budget.goalCents > 0)) {
          (false, _) => 'encore disponibles ce mois-ci',
          (true, true) => 'dépensés en trop par rapport à ton objectif',
          (true, false) => 'dépensés en trop ce mois-ci',
        }, style: AppText.body.copyWith(color: colors.muted)),
        SizedBox(height: HomeBlock.isCompact(context) ? 12 : 20),
        ThinProgressBar(
          value: budget.usedRatio,
          color: isOver ? colors.danger : colors.accent,
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${(budget.usedRatio * 100).round()} % utilisés',
              style: muted,
            ),
            if (budget.goalCents > 0)
              Text(
                'Objectif : garder ${formatEurosShort(budget.goalCents)}',
                style: muted,
              ),
          ],
        ),
      ],
    );
  }
}
