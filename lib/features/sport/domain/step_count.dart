import '../../../core/time/day.dart';

/// Nombre de pas d'un jour, saisi à la main.
class StepCount {
  const StepCount({required this.day, required this.steps});

  factory StepCount.fromJson(Map<String, Object?> json) => StepCount(
    day: Day.parse(json['day']! as String),
    steps: json['steps']! as int,
  );

  final Day day;
  final int steps;

  Map<String, Object?> toJson() => {'day': day.toIso(), 'steps': steps};
}
