import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'chart_axis.dart';

typedef ChartPoint = ({double x, double y});

/// Courbe dont un appui sélectionne le point le plus proche.
///
/// Un appui long permet de suivre la courbe du doigt. Un simple glissement est
/// laissé à la page, qui s'en sert pour changer de mois.
class TouchLineChart extends StatelessWidget {
  const TouchLineChart({
    required this.points,
    required this.minX,
    required this.maxX,
    required this.xLabels,
    required this.formatY,
    required this.semanticLabel,
    required this.onSelected,
    this.selectedX,
    this.target,
    this.isStep = false,
    this.fromZero = false,
    this.showDots = false,
    this.minRange = 0,
    super.key,
  });

  /// Points triés de gauche à droite, au moins un.
  final List<ChartPoint> points;
  final double minX;
  final double maxX;

  /// Textes sous l'axe, par position entière.
  final Map<int, String> xLabels;
  final String Function(double value) formatY;
  final String semanticLabel;

  /// Reçoit la position du point touché, ou `null` pour désélectionner.
  final ValueChanged<double?> onSelected;
  final double? selectedX;

  /// Ligne horizontale en pointillés, avec son nom.
  final ({double y, String label})? target;

  /// Marches d'escalier : la valeur change d'un coup.
  final bool isStep;

  /// Garde toujours le zéro visible.
  final bool fromZero;

  /// Marque chaque point. Sinon, seul le point choisi, ou le dernier, l'est.
  final bool showDots;

  /// Écart minimal entre le bas et le haut de l'échelle.
  final double minRange;

  static const _leftWidth = 54.0;
  static const _bottomHeight = 26.0;

  ChartPoint _nearest(double x) =>
      points.reduce((a, b) => (b.x - x).abs() < (a.x - x).abs() ? b : a);

  void _selectAt(double dx, double width, {bool toggle = false}) {
    final ratio = (dx - _leftWidth) / (width - _leftWidth);
    final x = _nearest(minX + ratio * (maxX - minX)).x;
    onSelected(toggle && x == selectedX ? null : x);
  }

  /// Point voisin, pour parcourir la courbe avec VoiceOver.
  ChartPoint _neighbour(int delta) {
    final current = points.indexWhere((point) => point.x == selectedX);
    final from = current < 0 ? points.length - 1 : current;
    return points[(from + delta).clamp(0, points.length - 1)];
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final caption = AppText.caption.copyWith(
      fontSize: 12,
      color: colors.muted,
      fontFamily: 'Geist',
    );
    final values = [
      for (final point in points) point.y,
      ?target?.y,
      if (fromZero) 0.0,
    ];
    final low = values.reduce(math.min);
    final axis = niceAxis(
      low,
      math.max(values.reduce(math.max), low + minRange),
    );
    final selected = selectedX == null ? points.last : _nearest(selectedX!);

    return Semantics(
      label: semanticLabel,
      value: formatY(selected.y),
      onIncrease: () => onSelected(_neighbour(1).x),
      onDecrease: () => onSelected(_neighbour(-1).x),
      increasedValue: formatY(_neighbour(1).y),
      decreasedValue: formatY(_neighbour(-1).y),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) => _selectAt(
            details.localPosition.dx,
            constraints.maxWidth,
            toggle: true,
          ),
          onLongPressStart: (details) =>
              _selectAt(details.localPosition.dx, constraints.maxWidth),
          onLongPressMoveUpdate: (details) =>
              _selectAt(details.localPosition.dx, constraints.maxWidth),
          child: LineChart(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 250),
            LineChartData(
              minX: minX,
              maxX: maxX,
              minY: axis.min,
              maxY: axis.max,
              lineTouchData: const LineTouchData(enabled: false),
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: axis.step,
                getDrawingHorizontalLine: (_) =>
                    FlLine(color: colors.line, strokeWidth: 1),
              ),
              extraLinesData: ExtraLinesData(
                horizontalLines: [
                  if (target case final target?)
                    HorizontalLine(
                      y: target.y,
                      color: colors.target,
                      strokeWidth: 1.5,
                      dashArray: [5, 5],
                      label: HorizontalLineLabel(
                        show: true,
                        alignment: Alignment.topLeft,
                        padding: const EdgeInsets.only(left: 4, bottom: 3),
                        style: caption.copyWith(
                          color: colors.target,
                          fontWeight: FontWeight.w600,
                        ),
                        labelResolver: (_) => target.label,
                      ),
                    ),
                ],
                verticalLines: [
                  if (selectedX != null)
                    VerticalLine(
                      x: selected.x,
                      color: colors.muted,
                      strokeWidth: 1,
                    ),
                ],
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: axis.step,
                    reservedSize: _leftWidth,
                    getTitlesWidget: (value, meta) => Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(formatY(value), style: caption),
                        ),
                      ),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    reservedSize: _bottomHeight,
                    getTitlesWidget: (value, meta) => SideTitleWidget(
                      meta: meta,
                      fitInside: SideTitleFitInsideData.fromTitleMeta(
                        meta,
                        distanceFromEdge: 0,
                      ),
                      child: Text(xLabels[value.round()] ?? '', style: caption),
                    ),
                  ),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: [for (final point in points) FlSpot(point.x, point.y)],
                  isStepLineChart: isStep,
                  lineChartStepData: const LineChartStepData(
                    stepDirection: LineChartStepData.stepDirectionForward,
                  ),
                  color: colors.accent,
                  barWidth: 2,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    checkToShowDot: (spot, _) =>
                        showDots || spot.x == selected.x,
                    getDotPainter: (spot, _, _, _) => FlDotCirclePainter(
                      radius: spot.x == selected.x ? 4.5 : 2.5,
                      color: colors.accent,
                      strokeColor: colors.background,
                      strokeWidth: spot.x == selected.x ? 2 : 1,
                    ),
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    color: colors.accent.withValues(alpha: .08),
                    cutOffY: fromZero ? 0 : axis.min,
                    applyCutOffY: true,
                  ),
                  aboveBarData: BarAreaData(
                    show: fromZero && axis.min < 0,
                    color: colors.accent.withValues(alpha: .08),
                    applyCutOffY: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
