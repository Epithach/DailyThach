import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/expenses/data/movement_repository.dart';
import 'package:dailythach/features/expenses/domain/movement_groups.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'expenses_helpers.dart';

void main() {
  test('regroupe par jour sans changer l’ordre', () {
    final groups = groupByDay([
      movement(id: 'c', day: Day(2026, 12, 16)),
      movement(id: 'b', day: Day(2026, 12, 15)),
      movement(id: 'a', day: Day(2026, 12, 15)),
    ]);
    expect(groups.map((g) => g.day.day), [16, 15]);
    expect(groups.last.movements.map((m) => m.id), ['b', 'a']);
  });

  final december = [
    income(),
    movement(
      cents: 640,
      title: 'Boulangerie',
      counterparty: 'Le Fournil',
      note: 'Goûter',
    ),
    movement(
      cents: 3850,
      counterparty: 'Marché des Halles',
      day: Day(2026, 12, 15),
    ),
    movement(cents: 1260, title: 'Pharmacie', day: Day(2026, 12, 14)),
    movement(cents: 5000, title: 'Novembre', day: Day(2026, 11, 30)),
  ];

  testWidgets('un appui sur le total dépensé ouvre les dépenses du mois', (
    tester,
  ) async {
    await pumpApp(tester, location: '/depenses', seed: seedMovements(december));
    await tester.tapAndSettle(find.text('Dépensé'));

    expect(find.text('3 dépenses'), findsOneWidget);
    expect(find.text('Salaire'), findsNothing);
    expect(find.text('Novembre'), findsNothing);
    // La somme des lignes est égale au total : 6,40 + 38,50 + 12,60.
    expect(findAmount('57,50 €'), findsOneWidget);
    expect(findAmount('−6,40 €'), findsOneWidget);
    expect(findAmount('−38,50 €'), findsOneWidget);
    expect(findAmount('−12,60 €'), findsOneWidget);
  });

  testWidgets('chaque ligne montre le jour, le bénéficiaire et le descriptif', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: '/depenses/detail/expense/2026-12',
      seed: seedMovements(december),
    );
    expect(find.text('Aujourd’hui'), findsOneWidget);
    expect(find.text('Hier'), findsOneWidget);
    expect(find.text('Lundi 14 décembre'), findsOneWidget);
    expect(find.text('Le Fournil · Goûter'), findsOneWidget);
    expect(find.text('Marché des Halles'), findsOneWidget);
  });

  testWidgets('un appui sur une ligne permet de la modifier', (tester) async {
    final container = await pumpApp(
      tester,
      location: '/depenses/detail/expense/2026-12',
      seed: seedMovements(december),
    );
    await tester.tapAndSettle(find.text('Boulangerie'));
    expect(find.text('Modifier la dépense'), findsOneWidget);
    await tester.fill('Montant', '7,20');
    await tester.tapAndSettle(find.text('Enregistrer'));

    final movements = container.read(movementsProvider).requireValue;
    expect(movements, hasLength(december.length));
    final edited = movements.firstWhere((m) => m.title == 'Boulangerie');
    expect(edited.amountCents, 720);
    expect(edited.counterparty, 'Le Fournil');
    expect(findAmount('58,30 €'), findsOneWidget);
  });

  testWidgets('le bouton + ajoute une dépense à la liste', (tester) async {
    await pumpApp(tester, location: '/depenses/detail/expense/2026-12');
    expect(find.text('Aucune dépense ce mois-ci.'), findsOneWidget);
    await tester.tapAndSettle(find.byTooltip('Ajouter la dépense'));
    await tester.fill('Montant', '11');
    await tester.fill('Titre', 'Cinéma');
    await tester.tapAndSettle(find.text('Ajouter la dépense'));
    expect(find.text('Cinéma'), findsOneWidget);
    expect(find.text('1 dépense'), findsOneWidget);
  });
}
