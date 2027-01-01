import 'package:dailythach/core/chart/touch_line_chart.dart';
import 'package:dailythach/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('un appui choisit le point le plus proche, puis le quitte', (
    tester,
  ) async {
    double? selected;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 354,
              height: 200,
              child: StatefulBuilder(
                builder: (context, setState) => TouchLineChart(
                  points: const [(x: 1, y: 2), (x: 5, y: 4), (x: 11, y: 3)],
                  minX: 1,
                  maxX: 11,
                  xLabels: const {1: '1', 11: '11'},
                  formatY: (value) => '$value',
                  semanticLabel: 'Courbe',
                  selectedX: selected,
                  onSelected: (x) => setState(() => selected = x),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final box = tester.getRect(find.byType(TouchLineChart));
    // 54 points d'étiquettes, puis 30 points par unité.
    final nearFive = Offset(box.left + 54 + 30 * 3.5, box.center.dy);
    await tester.tapAt(nearFive);
    await tester.pumpAndSettle();
    expect(selected, 5);
    await tester.tapAt(nearFive);
    await tester.pumpAndSettle();
    expect(selected, isNull);
    expect(tester.takeException(), isNull);
  });
}
