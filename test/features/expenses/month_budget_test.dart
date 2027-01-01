import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/expenses/domain/month_budget.dart';
import 'package:dailythach/features/expenses/domain/month_summary.dart';
import 'package:dailythach/features/expenses/domain/movement.dart';
import 'package:dailythach/features/expenses/domain/recurring_rule.dart';
import 'package:flutter_test/flutter_test.dart';

import 'expenses_helpers.dart';

RecurringRule _rule(
  Movement template, {
  Month lastMonth = const Month(2026, 11),
}) => RecurringRule(
  id: 'r',
  template: template,
  dayOfMonth: 20,
  lastMonth: lastMonth,
);

MonthBudget _budget({
  int incomeCents = 200000,
  int expenseCents = 90000,
  List<RecurringRule> rules = const [],
  int goalCents = 0,
}) => MonthBudget.of(
  month: december,
  summary: MonthSummary(incomeCents: incomeCents, expenseCents: expenseCents),
  rules: rules,
  goalCents: goalCents,
);

void main() {
  test('2 000 € − 900 € − 300 € à venir − 200 € d’objectif = 600 €', () {
    final budget = _budget(
      rules: [_rule(movement(cents: 30000))],
      goalCents: 20000,
    );
    expect(budget.availableCents, 60000);
    expect(budget.usedRatio, closeTo(1200 / 1800, .0001));
  });

  test('une rentrée mensuelle à venir est comptée', () {
    final budget = _budget(rules: [_rule(income(cents: 5000))]);
    expect(budget.availableCents, 115000);
  });

  test('une mensualité déjà enregistrée n’est pas comptée deux fois', () {
    final budget = _budget(
      rules: [_rule(movement(cents: 30000), lastMonth: december)],
    );
    expect(budget.availableCents, 110000);
  });

  test('sans objectif, l’objectif compte pour 0 €', () {
    expect(_budget().availableCents, 110000);
  });

  test('trop dépenser donne un montant négatif et plus de 100 % utilisés', () {
    final budget = _budget(expenseCents: 195000, goalCents: 20000);
    expect(budget.availableCents, -15000);
    expect(budget.usedRatio, closeTo(195 / 180, .0001));
    expect(_budget(incomeCents: 0, expenseCents: 0).usedRatio, 1);
  });
}
