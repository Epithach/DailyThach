import 'package:dailythach/features/sport/data/sport_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'sport_helpers.dart';

void main() {
  testWidgets('modifier un exo de la journée', (tester) async {
    final container = await pumpApp(
      tester,
      location: '/sport',
      size: tallScreen,
      seed: seedSport(
        exercises: [done(id: 'e', sets: 4, reps: 10, loadGrams: 42500)],
      ),
    );
    await tester.tapAndSettle(find.text('Développé couché'));
    expect(find.text('42,5'), findsOneWidget);
    await tester.fill('Durée', '20');
    await tester.fill('Charge', '45');
    await tester.tapAndSettle(find.text('Enregistrer'));
    expect(find.text('20 / 30 min'), findsOneWidget);
    expect(find.text('4 × 10 à 45 kg'), findsOneWidget);
    final exercises = container
        .read(sportDayProvider(wednesday))
        .requireValue
        .exercises;
    expect(exercises.single.id, 'e');
  });

  testWidgets('supprimer un exo demande une confirmation', (tester) async {
    await pumpApp(
      tester,
      location: '/sport',
      size: tallScreen,
      seed: seedSport(exercises: [done()]),
    );
    await tester.tapAndSettle(find.text('Développé couché'));
    await tester.tapAndSettle(find.text('Supprimer'));
    await tester.tapAndSettle(find.text('Annuler'));
    expect(find.text('15 / 30 min'), findsOneWidget);

    await tester.tapAndSettle(find.text('Supprimer'));
    await tester.tapAndSettle(find.text('Supprimer').last);
    expect(find.text('0 / 30 min'), findsOneWidget);
    expect(find.text('Développé couché'), findsNothing);
  });
}
