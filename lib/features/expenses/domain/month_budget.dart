import '../../../core/time/day.dart';
import 'month_summary.dart';
import 'movement.dart';
import 'recurring_rule.dart';

/// Ce qu'il reste à dépenser dans un mois, en centimes.
class MonthBudget {
  const MonthBudget({
    required this.summary,
    required this.upcoming,
    required this.goalCents,
  });

  factory MonthBudget.of({
    required Month month,
    required MonthSummary summary,
    required Iterable<RecurringRule> rules,
    required int goalCents,
  }) => MonthBudget(
    summary: summary,
    upcoming: MonthSummary.of(
      rules.map((rule) => rule.occurrenceIn(month)).whereType<Movement>(),
    ),
    goalCents: goalCents,
  );

  /// Mouvements déjà enregistrés.
  final MonthSummary summary;

  /// Mouvements mensuels prévus d'ici la fin du mois.
  final MonthSummary upcoming;
  final int goalCents;

  /// Rien n'est encore saisi pour ce mois.
  bool get isEmpty => summary.isEmpty && upcoming.isEmpty && goalCents == 0;

  int get _spentCents => summary.expenseCents + upcoming.expenseCents;

  /// Rentrées du mois, objectif d'économie déduit.
  int get _spendableCents =>
      summary.incomeCents + upcoming.incomeCents - goalCents;

  /// Rentrées − dépenses − objectif, mensualités à venir comprises.
  /// Négatif quand l'objectif n'est plus tenable.
  int get availableCents => _spendableCents - _spentCents;

  /// Part déjà utilisée : 1 quand tout est dépensé, davantage en cas de
  /// dépassement.
  double get usedRatio =>
      _spendableCents <= 0 ? 1 : _spentCents / _spendableCents;
}
