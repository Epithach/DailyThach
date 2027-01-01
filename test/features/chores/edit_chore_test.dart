import 'package:dailythach/features/chores/data/chore_repository.dart';
import 'package:dailythach/features/chores/domain/repetition.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'chores_helpers.dart';

void main() {
  testWidgets('modifier tous les champs depuis la fiche', (tester) async {
    final container = await pumpApp(
      tester,
      location: '/menage/tache/t',
      size: const Size(390, 1200),
      seed: seedChores([
        chore(id: 't', title: 'Draps', start: dec(2), every: 2, done: {dec(4)}),
      ]),
    );
    await tester.tapAndSettle(find.text('Modifier'));
    expect(find.text('Modifier la tâche'), findsOneWidget);
    await tester.fill('Titre', 'Changer les draps');
    await tester.fill('Tous les', '2');
    await tester.tapAndSettle(find.text('jours'));
    await tester.tapAndSettle(find.text('semaines').last);
    await tester.tapAndSettle(find.text('Première fois'));
    await tester.tapAndSettle(find.text('20').last);
    await tester.tapAndSettle(find.text('OK'));
    await tester.fill('Descriptif (facultatif)', 'À 60 °C.');
    await tester.tapAndSettle(find.text('Enregistrer'));

    // La prochaine date et le statut sont recalculés.
    expect(find.text('À venir'), findsOneWidget);
    expect(find.text('Dimanche 20 décembre'), findsOneWidget);
    expect(find.text('Toutes les 2 semaines'), findsOneWidget);
    final saved = container.read(choresProvider).requireValue.single;
    expect(saved.id, 't');
    expect(saved.title, 'Changer les draps');
    expect(saved.repetition, const Repetition(2, RepetitionUnit.weeks));
    expect(saved.description, 'À 60 °C.');
    expect(saved.completedDays, {dec(4)});
  });

  testWidgets('supprimer demande une confirmation', (tester) async {
    await pumpApp(
      tester,
      location: '/menage/tache/t',
      size: const Size(390, 1200),
      seed: seedChores([chore(id: 't', title: 'Draps')]),
    );
    await tester.tapAndSettle(find.text('Supprimer'));
    await tester.tapAndSettle(find.text('Annuler'));
    expect(find.text('Draps'), findsOneWidget);

    await tester.tapAndSettle(find.text('Supprimer'));
    await tester.tapAndSettle(find.text('Supprimer').last);
    expect(find.text('Draps'), findsNothing);
    expect(find.text('Aucune tâche pour l’instant'), findsOneWidget);
  });
}
