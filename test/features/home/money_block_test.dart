import 'package:dailythach/core/theme/app_colors.dart';
import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/core/widgets/progress.dart';
import 'package:dailythach/features/expenses/data/recurrence_repository.dart';
import 'package:dailythach/features/expenses/data/savings_goal_repository.dart';
import 'package:dailythach/features/expenses/domain/savings_goal.dart';
import 'package:dailythach/features/home/presentation/blocks/money_block.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import '../expenses/expenses_helpers.dart';

/// 2 000 € de rentrées, 900 € dépensés, et 300 € à venir le 20.
Future<void> _seed(ProviderContainer container) async {
  await seedMovements([
    income(cents: 200000, day: Day(2026, 12, 1)),
    movement(cents: 90000, day: Day(2026, 12, 10)),
  ])(container);
  await container
      .read(recurrenceRepositoryProvider)
      .saveMovement(
        movement(cents: 30000, title: 'Loyer', day: Day(2026, 11, 20)),
        schedule: (dayOfMonth: 20, endDay: null),
        today: Day(2026, 12, 16),
      );
}

Future<void> _saveGoal(ProviderContainer container, int cents) => container
    .read(savingsGoalRepositoryProvider)
    .save(SavingsGoal(month: december, cents: cents));

Text _available(WidgetTester tester) =>
    tester.widget(find.byKey(const Key('montant-disponible')));

double? _bar(WidgetTester tester) => tester
    .widget<ThinProgressBar>(
      find.descendant(
        of: find.byType(MoneyBlock),
        matching: find.byType(ThinProgressBar),
      ),
    )
    .value;

void main() {
  testWidgets('l’exemple de l’US donne 600 € disponibles', (tester) async {
    await pumpApp(
      tester,
      seed: (container) async {
        await _seed(container);
        await _saveGoal(container, 20000);
      },
    );
    expect(findAmount('600,00 €'), findsOneWidget);
    expect(_available(tester).style?.color, isNot(AppColors.light.danger));
    expect(find.text('67 % utilisés'), findsOneWidget);
    expect(_bar(tester), closeTo(2 / 3, .001));
    expect(findAmount('Objectif : garder 200 €'), findsOneWidget);
  });

  testWidgets('sans objectif, rien n’est déduit', (tester) async {
    await pumpApp(tester, seed: _seed);
    expect(findAmount('800,00 €'), findsOneWidget);
    expect(find.textContaining('Objectif'), findsNothing);
  });

  testWidgets('un dépassement s’affiche en rouge', (tester) async {
    await pumpApp(
      tester,
      seed: (container) async {
        await _seed(container);
        await _saveGoal(container, 95000);
      },
    );
    expect(findAmount('−150,00 €'), findsOneWidget);
    expect(_available(tester).style?.color, AppColors.light.danger);
    expect(
      find.text('dépensés en trop par rapport à ton objectif'),
      findsOneWidget,
    );
  });

  testWidgets('le montant suit une dépense ajoutée', (tester) async {
    await pumpApp(tester, seed: _seed);
    await tester.tapAndSettle(find.text('Dépenses'));
    await tester.tapAndSettle(find.text('Dépense'));
    await tester.fill('Montant', '50');
    await tester.fill('Titre', 'Courses');
    await tester.tapAndSettle(find.text('Ajouter la dépense'));
    await tester.tapAndSettle(find.text('Accueil'));
    expect(findAmount('750,00 €'), findsOneWidget);
  });
}
