import 'package:dailythach/core/time/day.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import 'expenses_helpers.dart';

void main() {
  String shownValue(WidgetTester tester) =>
      textOf(tester.widget(find.byKey(const Key('valeur-du-mois'))))!
          .replaceAll(RegExp('[\u00A0\u202F]'), ' ');

  testWidgets('affiche le mois en cours et ses deux totaux', (tester) async {
    await pumpApp(
      tester,
      location: '/depenses',
      seed: seedMovements([
        income(cents: 215000),
        movement(cents: 3850),
        movement(cents: 99900, day: Day(2026, 11, 30)),
      ]),
    );
    expect(find.text('Décembre 2026'), findsOneWidget);
    expect(findAmount('2 150,00 €'), findsOneWidget);
    expect(findAmount('38,50 €'), findsOneWidget);
  });

  testWidgets('un mois sans mouvement affiche 0 €', (tester) async {
    await pumpApp(tester, location: '/depenses');
    // Gagné, dépensé, solde, et le bas de l'échelle du graphique.
    expect(findAmount('0 €'), findsNWidgets(4));
  });

  testWidgets('le sélecteur bascule entre solde, dépenses et rentrées', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: '/depenses',
      seed: seedMovements([income(cents: 10000), movement(cents: 12500)]),
    );
    expect(shownValue(tester), '−25,00 €');
    await tester.tapAndSettle(find.text('Rentrées'));
    expect(shownValue(tester), '100,00 €');
    await tester.tapAndSettle(find.text('Dépenses').first);
    expect(shownValue(tester), '125,00 €');
  });

  testWidgets('les totaux suivent chaque ajout', (tester) async {
    final container = await pumpApp(tester, location: '/depenses');
    await tester.runAsync(
      () => seedMovements([movement(cents: 640)])(container),
    );
    await tester.settle();
    expect(findAmount('6,40 €'), findsOneWidget);
  });
}
