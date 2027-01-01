import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/expenses/data/movement_repository.dart';
import 'package:dailythach/features/expenses/domain/month_summary.dart';
import 'package:dailythach/features/expenses/domain/movement.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'expenses_helpers.dart';

void main() {
  test('additionne séparément les rentrées et les dépenses', () {
    final summary = MonthSummary.of([
      income(cents: 215000),
      movement(cents: 3850),
      movement(cents: 640),
    ]);
    expect(summary.incomeCents, 215000);
    expect(summary.expenseCents, 4490);
    expect(summary.balanceCents, 210510);
  });

  test('un mois sans mouvement vaut zéro', () {
    expect(MonthSummary.of([]).balanceCents, 0);
  });

  test('un mouvement se relit comme il a été enregistré', () {
    final original = movement(cents: 1234, title: 'Cinéma');
    final copy = Movement.fromJson(original.toJson());
    expect(copy.toJson(), original.toJson());
  });

  test('ne garde que le mois demandé, le plus récent d’abord', () async {
    final container = await createContainer();
    await seedMovements([
      movement(id: 'a', day: Day(2026, 12, 1)),
      movement(id: 'b', day: Day(2026, 12, 31)),
      movement(id: 'c', day: Day(2026, 11, 30)),
      movement(id: 'd', day: Day(2027, 12, 5)),
    ])(container);
    container.listen(monthMovementsProvider(december), (_, _) {});
    await container.read(movementsProvider.future);
    expect(container.read(monthMovementsProvider(december)).map((m) => m.id), [
      'b',
      'a',
    ]);
  });
}
