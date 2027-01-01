import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/chart/touch_line_chart.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/day.dart';
import '../../../../core/time/today.dart';
import '../../../../core/widgets/segmented_control.dart';
import '../../domain/kilos.dart';
import '../../domain/weight_entry.dart';
import '../../domain/weight_period.dart';
import '../sport_texts.dart';

/// Courbe du poids sur la semaine, le mois ou l'année.
class WeightChart extends ConsumerStatefulWidget {
  const WeightChart(this.entries, {super.key});

  final List<WeightEntry> entries;

  @override
  ConsumerState<WeightChart> createState() => _WeightChartState();
}

class _WeightChartState extends ConsumerState<WeightChart> {
  WeightPeriod _period = WeightPeriod.month;

  /// Jour touché sur la courbe.
  Day? _selected;

  @override
  Widget build(BuildContext context) {
    final range = _period.range(ref.watch(todayProvider));
    final trend = WeightTrend.of(widget.entries, range);
    final selected = trend.entries
        .where((entry) => entry.day == _selected)
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedControl(
          options: {
            for (final period in WeightPeriod.values) period: period.label,
          },
          selected: _period,
          onChanged: (period) => setState(() {
            _period = period;
            _selected = null;
          }),
        ),
        const SizedBox(height: 18),
        _ChartTitle(trend: trend, selected: selected),
        const SizedBox(height: 10),
        if (trend.entries.isNotEmpty)
          SizedBox(
            height: 210,
            child: TouchLineChart(
              semanticLabel: 'Évolution du poids, ${_period.label}',
              points: [
                for (final entry in trend.entries)
                  (
                    x: entry.day.differenceInDays(range.first).toDouble(),
                    y: entry.grams.toDouble(),
                  ),
              ],
              minX: 0,
              maxX: range.last.differenceInDays(range.first).toDouble(),
              xLabels: _xLabels(range),
              formatY: (grams) => gramsToInput(grams.round()),
              showDots: true,
              // Évite qu'un écart de 100 g paraisse énorme.
              minRange: 1000,
              selectedX: selected?.day.differenceInDays(range.first).toDouble(),
              onSelected: (x) => setState(
                () => _selected = x == null
                    ? null
                    : range.first.addDays(x.round()),
              ),
            ),
          ),
      ],
    );
  }

  Map<int, String> _xLabels(({Day first, Day last}) range) => switch (_period) {
    WeightPeriod.week => {
      for (var i = 0; i < 7; i++)
        i: '${range.first.addDays(i).longLabel.substring(0, 3)}.',
    },
    WeightPeriod.month => {
      for (final day in {1, 8, 16, 24, range.last.day}) day - 1: '$day',
    },
    WeightPeriod.year => {
      for (final month in [1, 4, 7, 10])
        Day(range.first.year, month, 1).differenceInDays(range.first): Month(
          range.first.year,
          month,
        ).shortName,
    },
  };
}

/// « −1,2 kg depuis le 1er décembre », ou le relevé touché.
class _ChartTitle extends StatelessWidget {
  const _ChartTitle({required this.trend, required this.selected});

  final WeightTrend trend;
  final WeightEntry? selected;

  @override
  Widget build(BuildContext context) {
    final (value, details) = switch ((selected, trend.change)) {
      (final entry?, _) => (
        formatWeight(entry.grams),
        'le ${entry.day.dayMonthLabel}',
      ),
      (_, final change?) => (
        formatWeightChange(change),
        'depuis le ${trend.entries.first.day.dayMonthLabel}',
      ),
      _ when trend.entries.isEmpty => ('', 'Aucun relevé sur cette période.'),
      _ => ('', 'Un deuxième relevé montrera l’écart.'),
    };
    return Text.rich(
      key: const Key('ecart-de-poids'),
      TextSpan(
        children: [
          if (value.isNotEmpty)
            TextSpan(
              text: '$value ',
              style: AppText.strong.copyWith(fontSize: 20),
            ),
          TextSpan(
            text: details,
            style: AppText.body.copyWith(color: context.colors.muted),
          ),
        ],
      ),
    );
  }
}
