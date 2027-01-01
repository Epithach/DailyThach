import 'package:dailythach/features/sport/domain/done_exercise.dart';
import 'package:dailythach/features/sport/domain/exercise_type.dart';
import 'package:dailythach/features/sport/domain/muscle.dart';
import 'package:dailythach/features/sport/domain/muscle_load.dart';
import 'package:dailythach/features/sport/presentation/body/body_map.dart';
import 'package:dailythach/features/sport/presentation/body/body_shapes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import 'sport_helpers.dart';

DoneExercise _bench({int? sets = 4, int? reps = 10}) => done(
  sets: sets,
  reps: reps,
  primary: {Muscle.chest},
  secondary: {Muscle.triceps},
);

String _selected(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('muscle-choisi'))).data!;

void main() {
  group('charge des muscles', () {
    test('sans exo, aucun muscle n’est colorié', () {
      expect(muscleLoads(const []), isEmpty);
    });

    test('un muscle secondaire compte pour moitié', () {
      final loads = muscleLoads([_bench()]);
      expect(loads[Muscle.chest]!.score, 4);
      expect(loads[Muscle.chest]!.level, LoadLevel.veryHigh);
      expect(loads[Muscle.triceps]!.score, 2);
      expect(loads[Muscle.triceps]!.level, LoadLevel.moderate);
      expect(loads, hasLength(2));
    });

    test('la couleur monte avec le volume et les exos', () {
      LoadLevel level(List<DoneExercise> exercises) =>
          muscleLoads(exercises)[Muscle.chest]!.level;
      expect(level([_bench(sets: 1)]), LoadLevel.low);
      expect(level([_bench(sets: 2)]), LoadLevel.moderate);
      expect(level([_bench(sets: 2), _bench(sets: 1)]), LoadLevel.high);
      expect(level([_bench(sets: 2), _bench(sets: 2)]), LoadLevel.veryHigh);
    });

    test('sans séries, la durée sert d’estimation', () {
      expect(
        muscleLoads([_bench(sets: null, reps: null)])[Muscle.chest]!.score,
        5,
      );
      final bike = done(
        type: ExerciseType.cardio,
        minutes: 20,
        primary: {Muscle.quadriceps},
      );
      expect(muscleLoads([bike])[Muscle.quadriceps]!.score, 2);
    });

    test('la mobilité ne colore pas le corps', () {
      final stretch = done(
        type: ExerciseType.mobility,
        primary: {Muscle.calves},
      );
      expect(muscleLoads([stretch]), isEmpty);
    });
  });

  test('chaque muscle est dessiné, de face ou de dos', () {
    expect({...frontMuscles.keys, ...backMuscles.keys}, Muscle.values.toSet());
  });

  testWidgets('un appui sur une zone montre ses exos', (tester) async {
    await pumpApp(
      tester,
      location: '/sport',
      size: const Size(390, 1200),
      seed: seedSport(exercises: [_bench()]),
    );
    await tester.tapAndSettle(find.text('Muscles travaillés'));
    expect(find.text('Face'), findsOneWidget);
    expect(find.text('Dos'), findsOneWidget);
    for (final level in LoadLevel.values) {
      expect(find.text(level.label), findsWidgets);
    }
    expect(_selected(tester), 'Pectoraux');

    Future<void> tapMuscle(Muscle muscle) async {
      final rect = tester.getRect(find.byType(BodyMap).hitTestable());
      await tester.tapAt(rect.topLeft + BodyMap.positionOf(muscle, rect.size));
      await tester.settle();
    }

    await tapMuscle(Muscle.triceps);
    expect(_selected(tester), 'Triceps');
    expect(find.text('Développé couché · secondaire'), findsOneWidget);

    await tapMuscle(Muscle.quadriceps);
    expect(_selected(tester), 'Quadriceps');
    expect(find.text('Au repos'), findsOneWidget);
  });

  testWidgets('le schéma suit un exo supprimé', (tester) async {
    await pumpApp(
      tester,
      location: '/sport',
      size: const Size(390, 1400),
      seed: seedSport(exercises: [_bench()]),
    );
    BodyMap map() => tester.widget(find.byType(BodyMap));
    expect(map().loads.keys, contains(Muscle.chest));
    await tester.tapAndSettle(find.text('Développé couché'));
    await tester.tapAndSettle(find.text('Supprimer'));
    await tester.tapAndSettle(find.text('Supprimer').last);
    expect(map().loads, isEmpty);
  });
}
