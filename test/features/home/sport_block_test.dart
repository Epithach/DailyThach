import 'package:dailythach/core/widgets/progress.dart';
import 'package:dailythach/features/sport/data/sport_repository.dart';
import 'package:dailythach/features/sport/domain/exercise_type.dart';
import 'package:dailythach/features/sport/domain/sport_goals.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import '../sport/sport_helpers.dart';

List<double> _rings(WidgetTester tester) => [
  for (final ring in tester.widgetList<ProgressRing>(find.byType(ProgressRing)))
    ring.value,
];

void main() {
  testWidgets('le bloc montre les pas et les minutes qui restent', (
    tester,
  ) async {
    await pumpApp(
      tester,
      seed: seedSport(steps: 5240, exercises: sampleExercises()),
    );
    expect(find.text('Sport restant'), findsOneWidget);
    expect(findNumber('2 760'), findsOneWidget);
    expect(find.text('5 min'), findsOneWidget);
    expect(find.text('10 min'), findsOneWidget);
    expect(find.text('Fait'), findsOneWidget);
    expect(_rings(tester), [5240 / 8000, 25 / 30, 0, 1]);
  });

  testWidgets('un objectif dépassé affiche 0, un type à 0 disparaît', (
    tester,
  ) async {
    await pumpApp(
      tester,
      seed: (container) async {
        await seedSport(steps: 9000, exercises: sampleExercises())(container);
        await container.read(goalsRepositoryProvider).save((
          from: wednesday,
          goals: const SportGoals(
            steps: 8000,
            minutes: {
              ExerciseType.strength: 20,
              ExerciseType.mobility: 0,
              ExerciseType.cardio: 20,
            },
          ),
        ));
      },
    );
    expect(find.text('0'), findsOneWidget);
    expect(find.text('mobilité'), findsNothing);
    expect(find.text('Fait'), findsNWidgets(2));
    expect(find.text('Journée de sport complète'), findsOneWidget);
  });
}
