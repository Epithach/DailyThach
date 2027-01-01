import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/collection.dart';
import '../../../core/storage/database.dart';
import '../../../core/time/day.dart';
import '../../../core/time/today.dart';
import '../domain/month_summary.dart';
import '../domain/movement.dart';
import 'recurrence_repository.dart';

final movementRepositoryProvider = Provider(
  (ref) => Collection<Movement>(
    ref.watch(databaseProvider),
    'movements',
    idOf: (movement) => movement.id,
    toJson: (movement) => movement.toJson(),
    fromJson: Movement.fromJson,
  ),
);

/// Tous les mouvements, du plus récent au plus ancien.
///
/// Les mouvements mensuels arrivés à échéance sont créés d'abord, à
/// l'ouverture de l'app et à chaque nouveau jour.
final movementsProvider = StreamProvider<List<Movement>>((ref) async* {
  final today = ref.watch(todayProvider);
  await ref.watch(recurrenceRepositoryProvider).createDueMovements(today);
  yield* ref
      .watch(movementRepositoryProvider)
      .watchAll()
      .map(
        (movements) => movements
          ..sort((a, b) {
            final byDay = b.day.compareTo(a.day);
            return byDay != 0 ? byDay : b.id.compareTo(a.id);
          }),
      );
});

/// Mouvements d'un mois, du plus récent au plus ancien.
final monthMovementsProvider = Provider.family<List<Movement>, Month>((
  ref,
  month,
) {
  final movements = ref.watch(movementsProvider).value ?? const [];
  return [
    for (final movement in movements)
      if (month.contains(movement.day)) movement,
  ];
});

final monthSummaryProvider = Provider.family<MonthSummary, Month>(
  (ref, month) => MonthSummary.of(ref.watch(monthMovementsProvider(month))),
);
