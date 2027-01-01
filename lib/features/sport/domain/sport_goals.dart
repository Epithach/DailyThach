import '../../../core/time/day.dart';
import 'exercise_type.dart';

/// Ce qu'il faut faire chaque jour.
class SportGoals {
  const SportGoals({required this.steps, required this.minutes});

  factory SportGoals.fromJson(Map<String, Object?> json) {
    final minutes = (json['minutes'] as Map?)?.cast<String, Object?>();
    return SportGoals(
      steps: json['steps']! as int,
      minutes: {
        for (final type in ExerciseType.values)
          type: minutes?[type.name] as int? ?? defaults.minutesFor(type),
      },
    );
  }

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

  Map<String, Object?> toJson() => {
    'steps': steps,
    'minutes': {
      for (final type in ExerciseType.values) type.name: minutesFor(type),
    },
  };
}

/// Objectifs valables à partir d'un jour, jusqu'au changement suivant.
typedef DatedGoals = ({Day from, SportGoals goals});

/// Objectifs en vigueur le jour [day].
///
/// Chaque changement est gardé avec sa date : les jours passés conservent donc
/// l'objectif qu'ils avaient.
SportGoals goalsOn(Day day, Iterable<DatedGoals> history) {
  DatedGoals? current;
  for (final entry in history) {
    if (entry.from.isAfter(day)) continue;
    if (current == null || entry.from.isAfter(current.from)) current = entry;
  }
  return current?.goals ?? SportGoals.defaults;
}
