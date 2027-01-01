import '../../../core/time/day.dart';
import 'movement.dart';

/// Règle « chaque mois, le 5 » qui crée des mouvements.
class RecurringRule {
  const RecurringRule({
    required this.id,
    required this.template,
    required this.dayOfMonth,
    required this.lastMonth,
    this.endDay,
  });

  factory RecurringRule.fromJson(Map<String, Object?> json) => RecurringRule(
    id: json['id']! as String,
    template: Movement.fromJson((json['template']! as Map).cast()),
    dayOfMonth: json['dayOfMonth']! as int,
    lastMonth: Month.parse(json['lastMonth']! as String),
    endDay: switch (json['endDay']) {
      final String iso => Day.parse(iso),
      _ => null,
    },
  );

  final String id;

  /// Modèle recopié chaque mois.
  final Movement template;

  /// De 1 à 31. Ramené au dernier jour quand le mois est trop court.
  final int dayOfMonth;

  /// Dernier mois déjà traité. Un mouvement supprimé à la main ne revient donc
  /// pas : son mois ne sera plus jamais traité.
  final Month lastMonth;
  final Day? endDay;

  RecurringRule copyWith({Movement? template, Month? lastMonth}) =>
      RecurringRule(
        id: id,
        template: template ?? this.template,
        dayOfMonth: dayOfMonth,
        lastMonth: lastMonth ?? this.lastMonth,
        endDay: endDay,
      );

  /// Mouvement prévu pour [month], ou `null` s'il est déjà traité ou si la
  /// règle est terminée.
  Movement? occurrenceIn(Month month) {
    final day = month.dayAt(dayOfMonth);
    if (month.compareTo(lastMonth) <= 0) return null;
    if (endDay != null && day.isAfter(endDay!)) return null;
    return template.copyAs(id: '${id}_${month.toIso()}', day: day);
  }

  /// Mouvements à créer jusqu'à [today] compris, et règle mise à jour.
  ({RecurringRule rule, List<Movement> movements}) catchUp(Day today) {
    final movements = <Movement>[];
    var handled = lastMonth;
    for (
      var month = lastMonth.add(1);
      !month.dayAt(dayOfMonth).isAfter(today);
      month = month.add(1)
    ) {
      final movement = occurrenceIn(month);
      if (movement != null) movements.add(movement);
      handled = month;
    }
    return (rule: copyWith(lastMonth: handled), movements: movements);
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'template': template.toJson(),
    'dayOfMonth': dayOfMonth,
    'lastMonth': lastMonth.toIso(),
    'endDay': endDay?.toIso(),
  };
}

/// Réglage « Mensuel » saisi dans le formulaire.
typedef MonthlySchedule = ({int dayOfMonth, Day? endDay});
