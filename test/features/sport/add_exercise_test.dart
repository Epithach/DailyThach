import 'package:dailythach/features/sport/data/sport_repository.dart';
import 'package:dailythach/features/sport/domain/done_exercise.dart';
import 'package:dailythach/features/sport/domain/exercise.dart';
import 'package:dailythach/features/sport/domain/exercise_catalog.dart';
import 'package:dailythach/features/sport/domain/exercise_type.dart';
import 'package:dailythach/features/sport/domain/kilos.dart';
import 'package:dailythach/features/sport/presentation/sport_texts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import 'sport_helpers.dart';

void main() {
  test('la recherche ignore les accents et les majuscules', () {
    final found = searchExercises(exerciseCatalog, ' DEVELOPPE ');
    expect(found.map((exercise) => exercise.name), [
      'Développé couché',
      'Développé incliné',
      'Développé militaire',
    ]);
  });

  test('la liste couvre les trois types, sans identifiant en double', () {
    for (final type in ExerciseType.values) {
      expect(
        exerciseCatalog.where((exercise) => exercise.type == type).length,
        greaterThanOrEqualTo(10),
      );
    }
    final ids = {for (final exercise in exerciseCatalog) exercise.id};
    expect(ids, hasLength(exerciseCatalog.length));
  });

  test('une charge se lit et s’écrit en grammes', () {
    expect(parseKilos('40'), 40000);
    expect(parseKilos('22,5'), 22500);
    expect(parseKilos('1.25'), 1250);
    expect(parseKilos('1,234'), isNull);
    expect(parseKilos('abc'), isNull);
    expect(gramsToInput(40000), '40');
    expect(gramsToInput(1250), '1,25');
    expect(gramsToInput(72050), '72,05');
  });

  test('le résumé de l’effort suit ce qui a été saisi', () {
    expect(
      done(sets: 4, reps: 10, loadGrams: 40000).effortLabel,
      '4 × 10 à 40 kg',
    );
    expect(done(sets: 3).effortLabel, '3 séries');
    expect(done(loadGrams: 22500).effortLabel, '22,5 kg');
    expect(done().effortLabel, isEmpty);
  });

  test('un exo enregistré sans séries se relit', () {
    final json = done().toJson()
      ..remove('sets')
      ..remove('reps')
      ..remove('loadGrams');
    expect(DoneExercise.fromJson(json).sets, isNull);
  });

  testWidgets('ajouter un exo de renforcement', (tester) async {
    final container = await pumpApp(
      tester,
      location: '/sport',
      size: tallScreen,
    );
    await tester.tapAndSettle(find.byTooltip('Ajouter un exo'));
    await tester.enterText(find.byType(TextField), 'couche');
    await tester.settle();
    await tester.tapAndSettle(find.text('Développé couché'));
    await tester.tapAndSettle(find.text('Ajouter à ma journée'));
    expect(find.text('Saisis une durée.'), findsOneWidget);
    await tester.fill('Durée', '15');
    await tester.fill('Séries', '4');
    await tester.fill('Répétitions', '10');
    await tester.fill('Charge', '40');
    await tester.tapAndSettle(find.text('Ajouter à ma journée'));

    // Retour à la page Sport, avec l'exo et la progression à jour.
    expect(find.text('Exos du jour'), findsOneWidget);
    expect(find.text('Développé couché'), findsOneWidget);
    expect(find.text('4 × 10 à 40 kg'), findsOneWidget);
    expect(find.text('15 / 30 min'), findsOneWidget);
    final saved = container
        .read(sportDayProvider(wednesday))
        .requireValue
        .exercises
        .single;
    expect(saved.loadGrams, 40000);
  });

  testWidgets('un exo de cardio demande seulement une durée', (tester) async {
    await pumpApp(tester, location: '/sport/exos/cardio');
    await tester.tapAndSettle(find.text('Ajouter un exo'));
    // La liste s'ouvre sur le type de la page.
    await tester.tapAndSettle(find.text('Vélo'));
    expect(find.text('Séries'), findsNothing);
    await tester.fill('Durée', '20');
    await tester.tapAndSettle(find.text('Ajouter à ma journée'));
    expect(findNumber('objectif de 20 min atteint'), findsOneWidget);
    expect(find.text('Vélo'), findsOneWidget);
  });

  testWidgets('une recherche sans résultat le dit', (tester) async {
    await pumpApp(tester, location: '/sport/ajouter');
    await tester.enterText(find.byType(TextField), 'parapente');
    await tester.settle();
    expect(
      find.text('Aucun exo ne correspond à « parapente ».'),
      findsOneWidget,
    );
  });
}
