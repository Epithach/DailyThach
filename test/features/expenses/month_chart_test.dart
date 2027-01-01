import 'package:dailythach/core/chart/touch_line_chart.dart';
import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/expenses/domain/month_curve.dart';
import 'package:dailythach/features/expenses/domain/month_summary.dart';
import 'package:dailythach/features/expenses/domain/movement.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import 'expenses_helpers.dart';

List<Movement> _movements() => [
  income(cents: 100000, day: Day(2026, 12, 1)),
  movement(cents: 25000, day: Day(2026, 12, 3)),
  movement(cents: 5000, day: Day(2026, 12, 3)),
];

TouchLineChart _chart(WidgetTester tester) =>
    tester.widget(find.byType(TouchLineChart));

String _value(WidgetTester tester) =>
    textOf(tester.widget(find.byKey(const Key('valeur-du-mois'))))!
        .replaceAll(RegExp('[\u00A0\u202F]'), ' ');

void main() {
  group('courbe du mois', () {
    List<int> curve(MonthView view, {Month month = december, Day? today}) =>
        monthCurve(
          movements: _movements(),
          month: month,
          view: view,
          today: today ?? Day(2026, 12, 5),
        );

    test('cumule le solde, les dépenses ou les rentrées jour après jour', () {
      expect(curve(MonthView.balance), [100000, 100000, 70000, 70000, 70000]);
      expect(curve(MonthView.expenses), [0, 0, 30000, 30000, 30000]);
      expect(curve(MonthView.income), everyElement(100000));
    });

    test('un mois passé va jusqu’au dernier jour', () {
      final past = curve(MonthView.balance, today: Day(2027, 1, 4));
      expect(past, hasLength(31));
      expect(past.last, 70000);
    });

    test('un mouvement daté plus loin prolonge la courbe', () {
      expect(curve(MonthView.balance, today: Day(2026, 12, 1)), hasLength(3));
    });
  });

  testWidgets('l’axe couvre tous les jours du mois', (tester) async {
    await pumpApp(
      tester,
      location: '/depenses',
      seed: seedMovements(_movements()),
    );
    expect((_chart(tester).minX, _chart(tester).maxX), (1, 31));
    for (final day in ['1', '8', '16', '24', '31']) {
      expect(
        find.descendant(
          of: find.byType(TouchLineChart),
          matching: find.text(day),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('un appui sur un jour affiche sa valeur', (tester) async {
    await pumpApp(
      tester,
      location: '/depenses',
      seed: seedMovements(_movements()),
    );
    expect(_value(tester), '700,00 €');
    final box = tester.getRect(find.byType(TouchLineChart));
    final dayWidth = (box.width - 54) / 30;
    await tester.tapAt(Offset(box.left + 54 + dayWidth, box.center.dy));
    await tester.settle();
    expect(find.text('2 décembre'), findsOneWidget);
    expect(_value(tester), '1 000,00 €');

    await tester.tapAndSettle(find.text('Dépenses').first);
    expect(_value(tester), '0 €');
  });

  testWidgets('le graphique suit un ajout et le sélecteur', (tester) async {
    await pumpApp(
      tester,
      location: '/depenses',
      seed: seedMovements(_movements()),
    );
    await tester.tapAndSettle(find.text('Dépense'));
    await tester.fill('Montant', '100');
    await tester.fill('Titre', 'Courses');
    await tester.tapAndSettle(find.text('Ajouter la dépense'));
    expect(_chart(tester).points.last.y, 60000);
    await tester.tapAndSettle(find.text('Rentrées').first);
    expect(_chart(tester).points.last.y, 100000);
  });
}
