import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/collection.dart';
import '../../../core/storage/database.dart';
import '../../../core/time/day.dart';
import '../domain/month_budget.dart';
import '../domain/savings_goal.dart';
import 'movement_repository.dart';
import 'recurrence_repository.dart';

final savingsGoalRepositoryProvider = Provider(
  (ref) => Collection<SavingsGoal>(
    ref.watch(databaseProvider),
    'savings_goals',
    idOf: (goal) => goal.month.toIso(),
    toJson: (goal) => goal.toJson(),
    fromJson: SavingsGoal.fromJson,
  ),
);

final _savingsGoalsProvider = StreamProvider<Map<Month, int>>(
  (ref) => ref
      .watch(savingsGoalRepositoryProvider)
      .watchAll()
      .map((goals) => {for (final goal in goals) goal.month: goal.cents}),
);

/// Objectif du mois en centimes, ou `null` s'il n'y en a pas.
final savingsGoalProvider = Provider.family<int?, Month>(
  (ref, month) => ref.watch(_savingsGoalsProvider).value?[month],
);

final monthBudgetProvider = Provider.family<MonthBudget, Month>(
  (ref, month) => MonthBudget.of(
    month: month,
    summary: ref.watch(monthSummaryProvider(month)),
    rules: ref.watch(recurringRulesProvider).value ?? const [],
    goalCents: ref.watch(savingsGoalProvider(month)) ?? 0,
  ),
);
