import 'package:dailythach/core/chart/touch_line_chart.dart';
import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/expenses/data/recurrence_repository.dart';
import 'package:dailythach/features/expenses/data/savings_goal_repository.dart';
import 'package:dailythach/features/expenses/domain/savings_goal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import 'expenses_helpers.dart';

Future<void> _seed(ProviderContainer container) async {
  await seedMovements([
    income(cents: 200000, day: Day(2026, 12, 1)),
    movement(cents: 77150, day: Day(2026, 12, 10)),
    income(cents: 200000, day: Day(2026, 11, 1)),
    movement(cents: 159230, day: Day(2026, 11, 20)),
  ])(container);
  // Le 20 novembre est payé, le 20 décembre est encore à venir.
  await container
      .read(recurrenceRepositoryProvider)
      .saveMovement(
        movement(cents: 9000, day: Day(2026, 11, 20)),
        schedule: (dayOfMonth: 20, endDay: null),
        today: Day(2026, 12, 16),
      );
}

Future<void> _saveGoal(ProviderContainer container, Month month, int cents) =>
    container
        .read(savingsGoalRepositoryProvider)
        .save(SavingsGoal(month: month, cents: cents));

TouchLineChart _chart(WidgetTester tester) =>
    tester.widget(find.byType(TouchLineChart));

String _remaining(WidgetTester tester) =>
    textOf(tester.widget(find.byKey(const Key('reste-a-depenser'))))!
        .replaceAll(RegExp('[\u00A0\u202F]'), ' ');

void main() {
  testWidgets('saisir, modifier puis retirer l’objectif du mois', (
    tester,
  ) async {
    await pumpApp(tester, location: '/depenses', seed: _seed);
    // Sans objectif, le graphique s'affiche normalement.
    expect(_chart(tester).target, isNull);

    await tester.tapAndSettle(find.text('Fixer un objectif d’économie'));
    expect(find.text('Économies de décembre'), findsOneWidget);
    await tester.tapAndSettle(find.text('Enregistrer'));
    expect(find.text('Saisis un montant.'), findsOneWidget);
    await tester.tapAndSettle(findAmount('300 €'));
    expect(
      tester.widget<Text>(find.byKey(const Key('reste-prevu'))).data,
      startsWith('838,50'),
    );
    await tester.tapAndSettle(find.text('Enregistrer'));
    expect(_chart(tester).target?.y, 30000);
    expect(_remaining(tester), 'Reste à dépenser 838,50 €');
    expect(
      findAmount('Après 300 € d’économies et 90 € de mensualités à venir'),
      findsOneWidget,
    );

    await tester.tapAndSettle(find.byTooltip('Modifier l’objectif'));
    await tester.fill('Montant à garder', '1200');
    await tester.tapAndSettle(find.text('Enregistrer'));
    expect(_remaining(tester), 'Objectif dépassé de 61,50 €');

    await tester.tapAndSettle(find.byTooltip('Modifier l’objectif'));
    await tester.tapAndSettle(find.text('Retirer l’objectif'));
    expect(_chart(tester).target, isNull);
    expect(find.text('Fixer un objectif d’économie'), findsOneWidget);
  });

  testWidgets('la ligne d’objectif accompagne seulement le solde', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: '/depenses',
      seed: (container) => _saveGoal(container, december, 30000),
    );
    expect(_chart(tester).target?.label, startsWith('Objectif 300'));
    await tester.tapAndSettle(find.text('Dépenses').first);
    expect(_chart(tester).target, isNull);
  });

  testWidgets('un mois terminé montre son bilan', (tester) async {
    await pumpApp(
      tester,
      location: '/depenses',
      seed: (container) async {
        await _seed(container);
        await _saveGoal(container, const Month(2026, 11), 30000);
      },
    );
    await tester.tapAndSettle(find.byTooltip('Mois précédent'));
    expect(find.text('Objectif tenu'), findsOneWidget);
    expect(
      findAmount('317,70 € gardés, pour un objectif de 300 €'),
      findsOneWidget,
    );
    // L'objectif de novembre ne vaut pas pour décembre.
    await tester.tapAndSettle(find.byTooltip('Mois suivant'));
    expect(find.text('Fixer un objectif d’économie'), findsOneWidget);
  });
}
