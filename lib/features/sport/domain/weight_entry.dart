import '../../../core/time/day.dart';

/// Poids relevé un jour donné, en grammes.
class WeightEntry {
  const WeightEntry({required this.day, required this.grams});

  factory WeightEntry.fromJson(Map<String, Object?> json) => WeightEntry(
    day: Day.parse(json['day']! as String),
    grams: json['grams']! as int,
  );

  final Day day;
  final int grams;

  Map<String, Object?> toJson() => {'day': day.toIso(), 'grams': grams};
}
