import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/expenses/data/movement_repository.dart';
import 'package:dailythach/features/expenses/domain/movement.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'expenses_helpers.dart';

void main() {
  List<Movement> saved(ProviderContainer container) =>
      container.read(movementsProvider).requireValue;

  testWidgets('une dépense complète est enregistrée et comptée', (
    tester,
  ) async {
    final container = await pumpApp(tester, location: '/depenses');
    await tester.tapAndSettle(find.text('Ajouter une dépense'));

    await tester.fill('Montant', '6,40');
    await tester.fill('Titre', 'Boulangerie');
    await tester.fill('Bénéficiaire', 'Le Fournil');
    await tester.fill('Descriptif', 'Goûter');
    await tester.tapAndSettle(find.text('Aucune'));
    await tester.tapAndSettle(find.text('Alimentation').last);
    await tester.tapAndSettle(find.text('Ajouter la dépense'));

    expect(find.text('Nouvelle dépense'), findsNothing);
    final expense = saved(container).single;
    expect(expense.type, MovementType.expense);
    expect(expense.amountCents, 640);
    expect(expense.title, 'Boulangerie');
    expect(expense.counterparty, 'Le Fournil');
    expect(expense.note, 'Goûter');
    expect(expense.categoryId, 'food');
    expect(expense.day, Day(2026, 12, 16));
    expect(findAmount('6,40 €'), findsOneWidget);
  });

  testWidgets('le montant et le titre sont obligatoires', (tester) async {
    final container = await pumpApp(tester, location: '/depenses');
    await tester.tapAndSettle(find.text('Ajouter une dépense'));
    await tester.tapAndSettle(find.text('Ajouter la dépense'));
    expect(find.text('Saisis un montant supérieur à 0.'), findsOneWidget);
    expect(find.text('Saisis un titre.'), findsOneWidget);

    await tester.fill('Montant', '0');
    await tester.fill('Titre', 'Rien');
    await tester.tapAndSettle(find.text('Ajouter la dépense'));
    expect(find.text('Saisis un montant supérieur à 0.'), findsOneWidget);
    expect(saved(container), isEmpty);
  });

  testWidgets('le descriptif s’arrête à 20 caractères', (tester) async {
    await pumpApp(tester, location: '/depenses');
    await tester.tapAndSettle(find.text('Ajouter une dépense'));
    await tester.fill('Descriptif', 'Un descriptif beaucoup trop long');
    expect(find.text('20/20'), findsOneWidget);
  });

  testWidgets('la date se change dans le calendrier', (tester) async {
    final container = await pumpApp(tester, location: '/depenses');
    await tester.tapAndSettle(find.text('Ajouter une dépense'));
    await tester.fill('Montant', '11');
    await tester.fill('Titre', 'Cinéma');
    await tester.tapAndSettle(find.text('16 déc. 2026'));
    await tester.tapAndSettle(find.text('7'));
    await tester.tapAndSettle(find.text('OK'));
    await tester.tapAndSettle(find.text('Ajouter la dépense'));
    expect(saved(container).single.day, Day(2026, 12, 7));
  });
}
