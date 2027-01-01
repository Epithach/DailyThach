import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/expenses/data/movement_repository.dart';
import 'package:dailythach/features/expenses/presentation/widgets/month_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import 'expenses_helpers.dart';

void main() {
  final movements = [
    movement(cents: 640),
    movement(cents: 5000, title: 'Loyer', day: Day(2026, 11, 3)),
    income(cents: 150000, day: Day(2025, 12, 1)),
  ];

  testWidgets('glisser affiche le mois précédent, puis ramène au suivant', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: '/depenses',
      seed: seedMovements(movements),
    );
    await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
    await tester.settle();
    expect(find.text('Novembre 2026'), findsOneWidget);
    expect(findAmount('50,00 €'), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.settle();
    expect(find.text('Décembre 2026'), findsOneWidget);
    expect(findAmount('6,40 €'), findsOneWidget);
  });

  testWidgets('on ne va pas au-delà du mois en cours', (tester) async {
    await pumpApp(tester, location: '/depenses');
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.settle();
    expect(find.text('Décembre 2026'), findsOneWidget);
  });

  testWidgets('la barre saute directement à un mois d’une autre année', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: '/depenses',
      seed: seedMovements(movements),
    );
    await tester.dragUntilVisible(
      find.text('Déc. 25'),
      find.byType(MonthBar),
      const Offset(150, 0),
    );
    await tester.tapAndSettle(find.text('Déc. 25'));
    expect(find.text('Décembre 2025'), findsOneWidget);
    expect(findAmount('1 500,00 €'), findsWidgets);
  });

  testWidgets('un mois passé offre les mêmes fonctions', (tester) async {
    final container = await pumpApp(
      tester,
      location: '/depenses',
      seed: seedMovements(movements),
    );
    await tester.tapAndSettle(find.text('Nov.'));

    // La date proposée tombe dans le mois affiché.
    await tester.tapAndSettle(find.text('Dépense'));
    await tester.fill('Montant', '20');
    await tester.fill('Titre', 'Oubli');
    await tester.tapAndSettle(find.text('Ajouter la dépense'));
    expect(findAmount('70,00 €'), findsOneWidget);
    expect(
      container.read(monthMovementsProvider(const Month(2026, 11))).first.day,
      Day(2026, 11, 30),
    );

    await tester.tapAndSettle(find.text('Dépensé'));
    expect(find.text('Novembre 2026'), findsOneWidget);
    expect(find.text('Loyer'), findsOneWidget);
    await tester.tapAndSettle(find.byTooltip('Retour'));
    expect(find.text('Novembre 2026'), findsOneWidget);
  });

  testWidgets('au changement de mois, la page suit', (tester) async {
    await pumpApp(
      tester,
      location: '/depenses',
      now: DateTime(2027, 1, 1, 8),
      seed: seedMovements(movements),
    );
    expect(find.text('Janvier 2027'), findsOneWidget);
    expect(find.text('Déc. 26'), findsOneWidget);
  });
}
