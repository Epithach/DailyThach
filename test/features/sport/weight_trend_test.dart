import 'package:dailythach/core/chart/touch_line_chart.dart';
import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/sport/domain/weight_entry.dart';
import 'package:dailythach/features/sport/domain/weight_period.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import 'sport_helpers.dart';

final _weights = {
  Day(2026, 3, 2): 76000,
  Day(2026, 12, 1): 73600,
  Day(2026, 12, 14): 72600,
  Day(2026, 12, 16): 72400,
};

TouchLineChart _chart(WidgetTester tester) =>
    tester.widget(find.byType(TouchLineChart));

String _title(WidgetTester tester) => tester
    .widget<Text>(find.byKey(const Key('ecart-de-poids')))
    .textSpan!
    .toPlainText()
    .replaceAll('\u00A0', ' ');

void main() {
  test('les périodes sont la semaine, le mois et l’année en cours', () {
    expect(WeightPeriod.week.range(wednesday), (
      first: Day(2026, 12, 14),
      last: Day(2026, 12, 20),
    ));
    expect(WeightPeriod.month.range(wednesday).last, Day(2026, 12, 31));
    expect(WeightPeriod.year.range(wednesday).first, Day(2026, 1, 1));
  });

  test('un jour sans relevé est absent, il ne vaut pas 0', () {
    final trend = WeightTrend.of([
      for (final MapEntry(key: day, value: grams) in _weights.entries)
        WeightEntry(day: day, grams: grams),
    ], WeightPeriod.month.range(wednesday));
    expect(trend.entries.map((entry) => entry.grams), [73600, 72600, 72400]);
    expect(trend.change, -1200);
  });

  test('un seul relevé n’a pas d’écart', () {
    final trend = WeightTrend.of([
      WeightEntry(day: wednesday, grams: 72400),
    ], WeightPeriod.week.range(wednesday));
    expect(trend.change, isNull);
  });

  testWidgets('le poids actuel ouvre la courbe, sur trois périodes', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: '/sport',
      size: tallScreen,
      seed: seedWeights(_weights),
    );
    await tester.tapAndSettle(find.text('Mon poids'));
    expect(_chart(tester).points, hasLength(3));
    expect(_title(tester), '−1,2 kg depuis le 1er décembre');

    await tester.tapAndSettle(find.text('Semaine'));
    expect(_chart(tester).points, hasLength(2));
    expect(_title(tester), '−0,2 kg depuis le 14 décembre');

    await tester.tapAndSettle(find.text('Année'));
    expect(_chart(tester).points, hasLength(4));
    expect(_title(tester), '−3,6 kg depuis le 2 mars');
  });

  testWidgets('un appui sur la courbe montre le relevé le plus proche', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: '/sport/poids',
      seed: seedWeights(_weights),
    );
    final box = tester.getRect(find.byType(TouchLineChart));
    final dayWidth = (box.width - 54) / 30;
    // Le 12 : le relevé le plus proche est celui du 14.
    await tester.tapAt(Offset(box.left + 54 + 11 * dayWidth, box.center.dy));
    await tester.settle();
    expect(_title(tester), '72,6 kg le 14 décembre');
  });

  testWidgets('une période sans relevé le dit', (tester) async {
    await pumpApp(
      tester,
      location: '/sport/poids',
      seed: seedWeights({Day(2026, 11, 3): 74000}),
    );
    expect(_title(tester), 'Aucun relevé sur cette période.');
    expect(find.byType(TouchLineChart), findsNothing);
  });
}
