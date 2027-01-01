import '../../../core/time/day.dart';
import 'weight_entry.dart';

/// Période affichée par la courbe de poids.
enum WeightPeriod {
  week('Semaine'),
  month('Mois'),
  year('Année');

  const WeightPeriod(this.label);

  final String label;

  /// Premier et dernier jour de la période en cours.
  ({Day first, Day last}) range(Day today) => switch (this) {
    WeightPeriod.week => (
      first: today.addDays(1 - today.weekday),
      last: today.addDays(7 - today.weekday),
    ),
    WeightPeriod.month => (
      first: Month.of(today).firstDay,
      last: Month.of(today).lastDay,
    ),
    WeightPeriod.year => (
      first: Day(today.year, 1, 1),
      last: Day(today.year, 12, 31),
    ),
  };
}

/// Relevés d'une période, du plus ancien au plus récent.
///
/// Un jour sans relevé est simplement absent : il ne vaut jamais 0.
class WeightTrend {
  WeightTrend._(this.entries);

  factory WeightTrend.of(
    Iterable<WeightEntry> entries,
    ({Day first, Day last}) range,
  ) => WeightTrend._(
    [
      for (final entry in entries)
        if (!entry.day.isBefore(range.first) && !entry.day.isAfter(range.last))
          entry,
    ]..sort((a, b) => a.day.compareTo(b.day)),
  );

  final List<WeightEntry> entries;

  /// Écart en grammes entre le premier et le dernier relevé de la période,
  /// `null` s'il y en a moins de deux.
  int? get change =>
      entries.length < 2 ? null : entries.last.grams - entries.first.grams;
}
