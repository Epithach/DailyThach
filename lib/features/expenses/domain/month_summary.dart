import 'movement.dart';

/// Ce que l'on regarde sur la page du mois.
enum MonthView {
  balance('Solde'),
  expenses('Dépenses'),
  income('Rentrées');

  const MonthView(this.label);

  final String label;
}

/// Totaux d'un mois, en centimes.
class MonthSummary {
  const MonthSummary({required this.incomeCents, required this.expenseCents});

  factory MonthSummary.of(Iterable<Movement> movements) {
    var income = 0;
    var expense = 0;
    for (final movement in movements) {
      if (movement.isExpense) {
        expense += movement.amountCents;
      } else {
        income += movement.amountCents;
      }
    }
    return MonthSummary(incomeCents: income, expenseCents: expense);
  }

  final int incomeCents;
  final int expenseCents;

  bool get isEmpty => incomeCents == 0 && expenseCents == 0;

  int get balanceCents => incomeCents - expenseCents;

  int valueFor(MonthView view) => switch (view) {
    MonthView.balance => balanceCents,
    MonthView.expenses => expenseCents,
    MonthView.income => incomeCents,
  };
}
