import '../../../core/time/day.dart';
import 'exercise_type.dart';

/// Un exo fait un jour donné.
///
/// Le nom est recopié : renommer ou supprimer un exo de la liste ne change pas
/// les journées passées.
class DoneExercise {
  const DoneExercise({
    required this.id,
    required this.day,
    required this.name,
    required this.type,
    required this.minutes,
  });

  factory DoneExercise.fromJson(Map<String, Object?> json) => DoneExercise(
    id: json['id']! as String,
    day: Day.parse(json['day']! as String),
    name: json['name']! as String,
    type: ExerciseType.values.byName(json['type']! as String),
    minutes: json['minutes']! as int,
  );

  final String id;
  final Day day;
  final String name;
  final ExerciseType type;
  final int minutes;

  Map<String, Object?> toJson() => {
    'id': id,
    'day': day.toIso(),
    'name': name,
    'type': type.name,
    'minutes': minutes,
  };
}
