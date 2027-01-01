import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/chart/touch_line_chart.dart';
import '../../../../core/money/money.dart';
import '../../../../core/time/day.dart';
import '../../../../core/time/today.dart';
import '../../data/movement_repository.dart';
import '../../data/savings_goal_repository.dart';
import '../../domain/month_curve.dart';
import '../../domain/month_summary.dart';

/// Valeurs de la courbe du mois, une par jour.
final monthCurveProvider =
    Provider.family<List<int>, ({Month month, MonthView view})>(
      (ref, key) => monthCurve(
        movements: ref.watch(monthMovementsProvider(key.month)),
        month: key.month,
        view: key.view,
        today: ref.watch(todayProvider),
      ),
    );

/// Courbe du mois. L'axe couvre toujours tous les jours du mois.
class MonthChart extends ConsumerWidget {
  const MonthChart({
    required this.month,
    required this.view,
    required this.selectedDay,
    required this.onDaySelected,
    super.key,
  });

  final Month month;
  final MonthView view;

  /// De 1 à 31, ou `null` si aucun jour n'est choisi.
  final int? selectedDay;
  final ValueChanged<int?> onDaySelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final curve = ref.watch(monthCurveProvider((month: month, view: view)));
    final goal = ref.watch(savingsGoalProvider(month));
    return SizedBox(
      height: 200,
      child: TouchLineChart(
        semanticLabel: '${view.label}, ${month.label}, jour par jour',
        points: [
          for (final (index, cents) in curve.indexed)
            (x: index + 1, y: cents.toDouble()),
        ],
        minX: 1,
        maxX: month.length.toDouble(),
        xLabels: {
          for (final day in {1, 8, 16, 24, month.length}) day: '$day',
        },
        formatY: (cents) => formatEurosShort(cents.round()),
        // L'objectif est une somme à garder : il se compare au solde.
        target: view == MonthView.balance && goal != null
            ? (y: goal.toDouble(), label: 'Objectif ${formatEurosShort(goal)}')
            : null,
        isStep: true,
        fromZero: true,
        // Sans mouvement, l'échelle va de 0 à 100 €.
        minRange: 10000,
        selectedX: selectedDay?.toDouble(),
        onSelected: (x) => onDaySelected(x?.round()),
      ),
    );
  }
}
