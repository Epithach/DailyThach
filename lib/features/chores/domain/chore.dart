import '../../../core/time/day.dart';
import 'repetition.dart';

/// Une tâche ménagère qui revient régulièrement.
class Chore {
  const Chore({
    required this.id,
    required this.title,
    required this.start,
    this.repetition = const Repetition.daily(),
    this.description = '',
    this.completedDays = const {},
  });

  factory Chore.fromJson(Map<String, Object?> json) => Chore(
    id: json['id']! as String,
    title: json['title']! as String,
    start: Day.parse(json['start']! as String),
    repetition: Repetition.fromJson((json['repetition']! as Map).cast()),
    description: json['description'] as String? ?? '',
    completedDays: {
      for (final day in json['completedDays'] as List? ?? const [])
        Day.parse(day as String),
    },
  );

  final String id;
  final String title;

  /// Date de la première fois.
  final Day start;
  final Repetition repetition;
  final String description;

  /// Jours où la tâche a été cochée.
  final Set<Day> completedDays;

  /// Copie cochée, ou décochée, pour [day].
  Chore withCompletion(Day day, {required bool isDone}) => copyWith(
    completedDays: isDone
        ? {...completedDays, day}
        : completedDays.difference({day}),
  );

  Chore copyWith({
    String? title,
    Day? start,
    Repetition? repetition,
    String? description,
    Set<Day>? completedDays,
  }) => Chore(
    id: id,
    title: title ?? this.title,
    start: start ?? this.start,
    repetition: repetition ?? this.repetition,
    description: description ?? this.description,
    completedDays: completedDays ?? this.completedDays,
  );

  bool isPlannedOn(Day day) => repetition.lastUntil(start, day) == day;

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'start': start.toIso(),
    'repetition': repetition.toJson(),
    'description': description,
    'completedDays': [for (final day in completedDays) day.toIso()],
  };
}
