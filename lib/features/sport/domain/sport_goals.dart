import 'exercise_type.dart';

/// Ce qu'il faut faire chaque jour.
class SportGoals {
  const SportGoals({required this.steps, required this.minutes});

  /// Objectifs proposés au premier lancement.
  static const defaults = SportGoals(
    steps: 8000,
    minutes: {
      ExerciseType.strength: 30,
      ExerciseType.mobility: 10,
      ExerciseType.cardio: 20,
    },
  );

  final int steps;

  /// Durée par type. 0 signifie qu'il n'y a rien à faire.
  final Map<ExerciseType, int> minutes;

  int minutesFor(ExerciseType type) => minutes[type] ?? 0;
}
