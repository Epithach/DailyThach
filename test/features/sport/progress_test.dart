import 'package:dailythach/core/widgets/progress.dart';
import 'package:dailythach/features/sport/domain/done_exercise.dart';
import 'package:dailythach/features/sport/domain/exercise_type.dart';
import 'package:dailythach/features/sport/domain/sport_day.dart';
import 'package:dailythach/features/sport/domain/sport_goals.dart';
import 'package:dailythach/features/sport/presentation/widgets/steps_summary.dart';
import 'package:dailythach/features/sport/presentation/widgets/type_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../helpers/pump_app.dart';
import 'sport_helpers.dart';

List<DoneExercise> _fullDay() => [
  done(minutes: 45),
  done(type: ExerciseType.mobility, minutes: 10),
  done(type: ExerciseType.cardio, minutes: 20),
];

/// Valeur des loaders de la page : pas, renforcement, mobilité, cardio.
List<double> _bars(WidgetTester tester) => [
  for (final parent in [StepsSummary, TypeRow])
    ...tester
        .widgetList<ThinProgressBar>(
          find.descendant(
            of: find.byType(parent),
            matching: find.byType(ThinProgressBar),
          ),
        )
        .map((bar) => bar.value),
];

void main() {
  test('le loader suit la part faite et reste plein au-delà', () {
    final day = SportDay(
      steps: 9000,
      exercises: [done(minutes: 15)],
      goals: SportGoals.defaults,
    );
    expect(day.stepsProgress, 1);
    expect(day.progressOf(ExerciseType.strength), .5);
    expect(day.isComplete, isFalse);
  });

  test('un type réglé sur 0 minute n’est pas compté', () {
    final day = SportDay(
      steps: 8000,
      exercises: [done(minutes: 30)],
      goals: const SportGoals(
        steps: 8000,
        minutes: {
          ExerciseType.strength: 30,
          ExerciseType.mobility: 0,
          ExerciseType.cardio: 0,
        },
      ),
    );
    expect(day.activeTypes, [ExerciseType.strength]);
    expect(day.isComplete, isTrue);
  });

  testWidgets('les pas et chaque type ont leur loader', (tester) async {
    await pumpApp(
      tester,
      location: '/sport',
      size: tallScreen,
      seed: seedSport(steps: 4000, exercises: sampleExercises()),
    );
    expect(_bars(tester), [.5, 25 / 30, 0, 1]);
    // Seul le cardio est terminé.
    expect(
      find.descendant(
        of: find.byType(TypeRow),
        matching: find.byIcon(LucideIcons.check),
      ),
      findsOneWidget,
    );
    expect(find.text('Journée de sport complète'), findsNothing);
  });

  testWidgets('atteindre le dernier objectif complète la journée', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: '/sport',
      size: tallScreen,
      seed: seedSport(steps: 7999, exercises: _fullDay()),
    );
    expect(find.text('Journée de sport complète'), findsNothing);
    await tester.tapAndSettle(find.text('Saisir mes pas'));
    await tester.fill('Total du jour', '8200');
    await tester.tapAndSettle(find.text('Enregistrer'));
    expect(_bars(tester), [1, 1, 1, 1]);
    expect(find.text('Objectif atteint'), findsOneWidget);
    expect(find.text('Journée de sport complète'), findsOneWidget);
  });
}
