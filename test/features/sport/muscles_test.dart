import 'package:dailythach/features/sport/data/exercise_repository.dart';
import 'package:dailythach/features/sport/domain/exercise.dart';
import 'package:dailythach/features/sport/domain/exercise_catalog.dart';
import 'package:dailythach/features/sport/domain/exercise_type.dart';
import 'package:dailythach/features/sport/domain/muscle.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

const _large = Size(390, 1100);

void main() {
  test('chaque exo a un muscle principal, jamais compté deux fois', () {
    for (final exercise in exerciseCatalog) {
      expect(exercise.primary, isNotEmpty, reason: exercise.name);
      expect(
        exercise.primary.intersection(exercise.secondary),
        isEmpty,
        reason: exercise.name,
      );
    }
  });

  test('le développé couché compte pour les pectoraux et les triceps', () {
    final bench = exerciseCatalog.firstWhere(
      (exercise) => exercise.id == 'developpe-couche',
    );
    expect(bench.primary, {Muscle.chest});
    expect(bench.secondary, contains(Muscle.triceps));
  });

  test('un exo sans muscles enregistrés se relit', () {
    final exercise = Exercise.fromJson(const {
      'id': 'x',
      'name': 'X',
      'type': 'cardio',
    });
    expect(exercise.primary, isEmpty);
  });

  testWidgets('la liste et la fiche indiquent les muscles', (tester) async {
    await pumpApp(tester, location: '/sport/ajouter', size: _large);
    expect(find.text('Pectoraux, triceps, épaules'), findsOneWidget);
    await tester.tapAndSettle(find.text('Mobilité'));
    await tester.tapAndSettle(find.text('Étirement des épaules'));
    expect(
      find.textContaining('Étire surtout : épaules', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('créer un exo et choisir ses muscles', (tester) async {
    final container = await pumpApp(
      tester,
      location: '/sport/ajouter',
      size: _large,
    );
    await tester.scrollUntilVisible(
      find.text('Créer mon exo'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tapAndSettle(find.text('Créer mon exo'));
    await tester.tapAndSettle(find.text('Créer l’exo'));
    expect(find.text('Saisis un nom.'), findsOneWidget);
    expect(find.text('Choisis au moins un muscle.'), findsOneWidget);

    await tester.fill('Nom', 'Montée sur banc');
    // Secondaire, principal, puis retiré au troisième appui.
    await tester.tapAndSettle(find.text('Mollets'));
    await tester.tapAndSettle(find.text('Quadriceps'));
    await tester.tapAndSettle(find.text('Quadriceps'));
    for (var i = 0; i < 3; i++) {
      await tester.tapAndSettle(find.text('Biceps'));
    }
    await tester.tapAndSettle(find.text('Créer l’exo'));

    final created = container.read(exercisesProvider).last;
    expect(created.name, 'Montée sur banc');
    expect(created.type, ExerciseType.strength);
    expect(created.primary, {Muscle.quadriceps});
    expect(created.secondary, {Muscle.calves});

    // La saisie s'ouvre aussitôt avec le nouvel exo.
    await tester.fill('Durée', '10');
    await tester.tapAndSettle(find.text('Ajouter à ma journée'));
    expect(find.text('Montée sur banc'), findsOneWidget);
  });
}
