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

  /// Part de l'objectif déjà faite, entre 0 et 1. Dépasser l'objectif laisse
  /// le loader plein.
  double get stepsProgress => _progress(steps, goals.steps);

  double progressOf(ExerciseType type) =>
      _progress(minutesDone(type), goals.minutesFor(type));

  /// Types qui ont une durée à faire. Ceux réglés sur 0 ne comptent pas.
  List<ExerciseType> get activeTypes => [
    for (final type in ExerciseType.values)
      if (goals.minutesFor(type) > 0) type,
  ];

  bool get isComplete =>
      stepsProgress == 1 && activeTypes.every((type) => progressOf(type) == 1);

  static double _progress(int done, int goal) =>
      goal == 0 || done >= goal ? 1 : done / goal;

  /// Pas encore à faire, jamais négatif.
  int get stepsLeft => steps >= goals.steps ? 0 : goals.steps - steps;

  /// Minutes encore à faire, jamais négatif.
  int minutesLeft(ExerciseType type) {
    final left = goals.minutesFor(type) - minutesDone(type);
    return left < 0 ? 0 : left;
  }
}
