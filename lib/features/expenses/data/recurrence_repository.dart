import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sembast/sembast.dart';

import '../../../core/storage/collection.dart';
import '../../../core/storage/database.dart';
import '../../../core/storage/new_id.dart';
import '../../../core/time/day.dart';
import '../domain/movement.dart';
import '../domain/recurring_rule.dart';
import 'movement_repository.dart';

final recurrenceRepositoryProvider = Provider(
  (ref) => RecurrenceRepository(
    ref.watch(databaseProvider),
    ref.watch(movementRepositoryProvider),
  ),
);

final recurringRulesProvider = StreamProvider<List<RecurringRule>>(
  (ref) => ref.watch(recurrenceRepositoryProvider).rules.watchAll(),
);

/// Règle d'un mouvement, ou `null` s'il n'est pas (ou plus) mensuel.
final recurringRuleProvider = Provider.family<RecurringRule?, String?>((
  ref,
  id,
) {
  final rules = ref.watch(recurringRulesProvider).value ?? const [];
  for (final rule in rules) {
    if (rule.id == id) return rule;
  }
  return null;
});

/// Enregistre les mouvements et leurs règles mensuelles.
class RecurrenceRepository {
  RecurrenceRepository(this._database, this._movements)
    : rules = Collection(
        _database,
        'recurring-rules',
        idOf: (rule) => rule.id,
        toJson: (rule) => rule.toJson(),
        fromJson: RecurringRule.fromJson,
      );

  final Database _database;
  final Collection<Movement> _movements;
  final Collection<RecurringRule> rules;

  /// Enregistre un mouvement, nouveau ou modifié.
  ///
  /// Avec [schedule], il devient ou reste mensuel. Sans, sa règle s'arrête et
  /// les mouvements déjà créés restent en place.
  Future<void> saveMovement(
    Movement movement, {
    required MonthlySchedule? schedule,
    required Day today,
  }) async {
    final ruleId = movement.recurrenceId;
    final existing = ruleId == null ? null : await rules.read(ruleId);
    if (schedule == null) {
      await _database.transaction((transaction) async {
        await _movements.save(
          movement.withRecurrence(null),
          transaction: transaction,
        );
        if (existing != null) {
          await rules.delete(existing.id, transaction: transaction);
        }
      });
      return;
    }

    final month = Month.of(movement.day);
    final id = existing?.id ?? newId();
    final linked = movement.withRecurrence(id);
    final lastMonth = existing?.lastMonth ?? month;
    final rule = RecurringRule(
      id: id,
      // Corriger un ancien mois ne doit pas changer les mois à venir.
      template: existing == null || month.compareTo(lastMonth) >= 0
          ? linked
          : existing.template,
      dayOfMonth: schedule.dayOfMonth,
      endDay: schedule.endDay,
      lastMonth: lastMonth,
    );
    await _database.transaction((transaction) async {
      await _movements.save(linked, transaction: transaction);
      await rules.save(rule, transaction: transaction);
    });
    await createDueMovements(today);
  }

  /// Crée les mouvements mensuels arrivés à échéance depuis la dernière fois.
  Future<void> createDueMovements(Day today) async {
    final results = [
      for (final rule in await rules.readAll())
        (before: rule, after: rule.catchUp(today)),
    ];
    final changed = [
      for (final result in results)
        if (result.before.lastMonth != result.after.rule.lastMonth)
          result.after,
    ];
    if (changed.isEmpty) return;
    await _database.transaction((transaction) async {
      for (final (:rule, :movements) in changed) {
        for (final movement in movements) {
          await _movements.save(movement, transaction: transaction);
        }
        await rules.save(rule, transaction: transaction);
      }
    });
  }

  /// Supprime un mouvement, et sa règle si [stopRecurrence] est vrai.
  Future<void> deleteMovement(
    Movement movement, {
    required bool stopRecurrence,
  }) => _database.transaction((transaction) async {
    await _movements.delete(movement.id, transaction: transaction);
    if (stopRecurrence && movement.recurrenceId != null) {
      await rules.delete(movement.recurrenceId!, transaction: transaction);
    }
  });
}
