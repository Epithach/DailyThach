import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money/money.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/day.dart';
import '../../../../core/widgets/segmented_control.dart';
import '../../data/movement_repository.dart';
import '../../domain/month_summary.dart';
import 'month_chart.dart';

/// Choix du sélecteur, gardé d'un mois à l'autre.
final monthViewProvider = NotifierProvider<MonthViewNotifier, MonthView>(
  MonthViewNotifier.new,
);

class MonthViewNotifier extends Notifier<MonthView> {
  @override
  MonthView build() => MonthView.balance;

  void select(MonthView view) => state = view;
}

/// Sélecteur solde, dépenses ou rentrées, avec la valeur et la courbe.
class MonthOverview extends ConsumerStatefulWidget {
  const MonthOverview({required this.month, super.key});

  final Month month;

  @override
  ConsumerState<MonthOverview> createState() => _MonthOverviewState();
}

class _MonthOverviewState extends ConsumerState<MonthOverview> {
  /// Jour touché sur la courbe.
  int? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final month = widget.month;
    final view = ref.watch(monthViewProvider);
    final curve = ref.watch(monthCurveProvider((month: month, view: view)));
    // La courbe peut raccourcir après une suppression.
    final day = (_selectedDay ?? 0) > curve.length ? null : _selectedDay;
    final cents = day == null
        ? ref.watch(monthSummaryProvider(month)).valueFor(view)
        : curve[day - 1];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedControl(
          options: {for (final view in MonthView.values) view: view.label},
          selected: view,
          onChanged: ref.read(monthViewProvider.notifier).select,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(
                day == null
                    ? '${view.label} du mois'
                    : month.dayAt(day).dayMonthLabel,
                style: AppText.body.copyWith(color: context.colors.muted),
              ),
            ),
            Text(
              formatEuros(cents),
              key: const Key('valeur-du-mois'),
              style: AppText.strong.copyWith(fontSize: 20),
            ),
          ],
        ),
        const SizedBox(height: 12),
        MonthChart(
          month: month,
          view: view,
          selectedDay: day,
          onDaySelected: (day) => setState(() => _selectedDay = day),
        ),
      ],
    );
  }
}
