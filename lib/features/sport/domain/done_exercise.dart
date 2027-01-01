import '../../../core/time/day.dart';
import 'exercise.dart';
import 'exercise_type.dart';

/// Un exo fait un jour donné.
///
/// L'exo choisi est recopié en entier : le modifier ou le retirer de la liste ne
/// change pas les journées passées.
class DoneExercise {
  const DoneExercise({
    required this.id,
    required this.day,
    required this.exercise,
    required this.minutes,
    this.sets,
    this.reps,
    this.loadGrams,
  });

  factory DoneExercise.fromJson(Map<String, Object?> json) => DoneExercise(
    id: json['id']! as String,
    day: Day.parse(json['day']! as String),
    exercise: Exercise.fromJson((json['exercise']! as Map).cast()),
    minutes: json['minutes']! as int,
    sets: json['sets'] as int?,
    reps: json['reps'] as int?,
    loadGrams: json['loadGrams'] as int?,
  );

  final String id;
  final Day day;
  final Exercise exercise;
  final int minutes;

  /// Facultatifs, et seulement pour le renforcement.
  final int? sets;
  final int? reps;
  final int? loadGrams;

  String get name => exercise.name;
  ExerciseType get type => exercise.type;

  Map<String, Object?> toJson() => {
    'id': id,
    'day': day.toIso(),
    'exercise': exercise.toJson(),
    'minutes': minutes,
    'sets': sets,
    'reps': reps,
    'loadGrams': loadGrams,
  };
}
