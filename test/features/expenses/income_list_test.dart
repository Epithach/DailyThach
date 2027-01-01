import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/expenses/data/movement_repository.dart';
import 'package:dailythach/features/expenses/domain/movement.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'expenses_helpers.dart';

void main() {
  final movements = [
    movement(cents: 640),
    movement(
      type: MovementType.income,
      cents: 215000,
      title: 'Salaire',
      counterparty: 'Employeur',
      day: Day(2026, 12, 1),
    ),
    income(cents: 15840, title: 'Remboursement', day: Day(2026, 12, 15)),
  ];

  testWidgets('un appui sur le total gagné ouvre les rentrées du mois', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: '/depenses',
      seed: seedMovements(movements),
    );
    await tester.tapAndSettle(find.text('Gagné'));

    expect(find.text('2 rentrées'), findsOneWidget);
    expect(find.text('Courses'), findsNothing);
    // La somme des lignes est égale au total affiché.
    expect(findAmount('2 308,40 €'), findsOneWidget);
    expect(findAmount('+2 150,00 €'), findsOneWidget);
    expect(findAmount('+158,40 €'), findsOneWidget);
    // Regroupées par jour, avec la provenance.
    expect(find.text('Hier'), findsOneWidget);
    expect(find.text('Mardi 1er décembre'), findsOneWidget);
    expect(find.text('Employeur'), findsOneWidget);
  });

  testWidgets('un appui sur une ligne permet de la modifier', (tester) async {
    final container = await pumpApp(
      tester,
      location: '/depenses/detail/income/2026-12',
      seed: seedMovements(movements),
    );
    await tester.tapAndSettle(find.text('Salaire'));
    expect(find.text('Modifier la rentrée'), findsOneWidget);
    await tester.fill('Provenance', 'Nouvel employeur');
    await tester.tapAndSettle(find.text('Enregistrer'));

    final salary = container
        .read(movementsProvider)
        .requireValue
        .firstWhere((m) => m.title == 'Salaire');
    expect(salary.counterparty, 'Nouvel employeur');
    expect(salary.type, MovementType.income);
  });
}
