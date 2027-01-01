import '../../../core/time/day.dart';

enum RepetitionUnit {
  days('jours'),
  weeks('semaines'),
  months('mois');

  const RepetitionUnit(this.label);

  final String label;
}

/// Rythme d'une tâche : « tous les 2 jours », « tous les mois »…
///
/// Les dates partent toujours du premier jour, jamais de la dernière fois où
/// la tâche a été faite. Un retard ne décale donc rien.
class Repetition {
  const Repetition(this.interval, this.unit) : assert(interval >= 1);

  const Repetition.daily() : this(1, RepetitionUnit.days);

  factory Repetition.fromJson(Map<String, Object?> json) => Repetition(
    json['interval']! as int,
    RepetitionUnit.values.byName(json['unit']! as String),
  );

  /// Nombre d'unités entre deux dates, au moins 1.
  final int interval;
  final RepetitionUnit unit;

  /// Date numéro [index], en comptant [start] comme numéro 0.
  Day occurrence(Day start, int index) => switch (unit) {
    RepetitionUnit.days => start.addDays(index * interval),
    RepetitionUnit.weeks => start.addDays(index * interval * 7),
    // Repart de `start` à chaque fois : le 31 janvier donne le 28 février,
    // puis bien le 31 mars.
    RepetitionUnit.months => start.addMonths(index * interval),
  };

  /// Numéro de la dernière date prévue jusqu'à [day] compris, -1 s'il n'y en a
  /// pas encore.
  int _lastIndex(Day start, Day day) {
    if (day.isBefore(start)) return -1;
    final index = switch (unit) {
      RepetitionUnit.days => day.differenceInDays(start) ~/ interval,
      RepetitionUnit.weeks => day.differenceInDays(start) ~/ (interval * 7),
      RepetitionUnit.months =>
        Month.of(day).differenceInMonths(Month.of(start)) ~/ interval,
    };
    return occurrence(start, index).isAfter(day) ? index - 1 : index;
  }

  /// Dernière date prévue jusqu'à [day] compris, ou `null` avant [start].
  Day? lastUntil(Day start, Day day) {
    final index = _lastIndex(start, day);
    return index < 0 ? null : occurrence(start, index);
  }

  /// Première date prévue après [day].
  Day nextAfter(Day start, Day day) =>
      occurrence(start, _lastIndex(start, day) + 1);

  Map<String, Object?> toJson() => {'interval': interval, 'unit': unit.name};

  @override
  bool operator ==(Object other) =>
      other is Repetition && other.interval == interval && other.unit == unit;

  @override
  int get hashCode => Object.hash(interval, unit);
}
