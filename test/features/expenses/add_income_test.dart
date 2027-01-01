import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/expenses/data/movement_repository.dart';
import 'package:dailythach/features/expenses/domain/movement.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'expenses_helpers.dart';

void main() {
  testWidgets('une rentrée complète est enregistrée et comptée', (
    tester,
  ) async {
    final container = await pumpApp(tester, location: '/depenses');
    await tester.tapAndSettle(find.text('Rentrée'));
    expect(find.text('Nouvelle rentrée'), findsOneWidget);

    await tester.fill('Montant', '2150');
    await tester.fill('Titre', 'Salaire');
    await tester.fill('Provenance', 'Employeur');
    await tester.fill('Descriptif', 'Décembre');
    await tester.tapAndSettle(find.text('Aucune'));
    // Les catégories de dépenses ne sont pas proposées ici.
    expect(find.text('Alimentation'), findsNothing);
    await tester.tapAndSettle(find.text('Remboursement').last);
    await tester.tapAndSettle(find.text('Ajouter la rentrée'));

    final income = container.read(movementsProvider).requireValue.single;
    expect(income.type, MovementType.income);
    expect(income.amountCents, 215000);
    expect(income.counterparty, 'Employeur');
    expect(income.note, 'Décembre');
    expect(income.categoryId, 'refund');
    expect(income.day, Day(2026, 12, 16));
    expect(findAmount('2 150,00 €'), findsNWidgets(2));
  });

  testWidgets('le montant et le titre sont obligatoires', (tester) async {
    final container = await pumpApp(tester, location: '/depenses');
    await tester.tapAndSettle(find.text('Rentrée'));
    await tester.tapAndSettle(find.text('Ajouter la rentrée'));
    expect(find.text('Saisis un montant supérieur à 0.'), findsOneWidget);
    expect(find.text('Saisis un titre.'), findsOneWidget);
    expect(container.read(movementsProvider).requireValue, isEmpty);
  });
}
