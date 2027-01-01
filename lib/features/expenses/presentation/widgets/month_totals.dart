import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money/money.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/day.dart';
import '../../data/movement_repository.dart';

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
          child: _Total(label: 'Gagné', cents: summary.incomeCents),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _Total(label: 'Dépensé', cents: summary.expenseCents),
        ),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.cents});

  final String label;
  final int cents;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.small.copyWith(color: context.colors.muted)),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formatEuros(cents),
            style: AppText.title.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    ),
  );
}
