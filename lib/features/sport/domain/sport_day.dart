import 'done_exercise.dart';
import 'exercise_type.dart';
import 'sport_goals.dart';

/// Tout ce qui a été fait un jour donné, et les objectifs de ce jour.
class SportDay {
  const SportDay({
    required this.steps,
    required this.exercises,
    required this.goals,
  });

  final int steps;
  final List<DoneExercise> exercises;
  final SportGoals goals;

  List<DoneExercise> exercisesOf(ExerciseType type) => [
    for (final exercise in exercises)
      if (exercise.type == type) exercise,
  ];

  int minutesDone(ExerciseType type) =>
      exercisesOf(type).fold(0, (total, exercise) => total + exercise.minutes);

  /// Minutes encore à faire, jamais négatif.
  int minutesLeft(ExerciseType type) {
    final left = goals.minutesFor(type) - minutesDone(type);
    return left < 0 ? 0 : left;
  }
}
