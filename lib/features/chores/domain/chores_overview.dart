import '../../../core/time/day.dart';
import 'chore.dart';
import 'chore_status.dart';

/// Toutes les tâches d'un jour, rangées par statut.
class ChoresOverview {
  const ChoresOverview(this._byStatus);

  factory ChoresOverview.of(Iterable<Chore> chores, Day today) {
    final states = [for (final chore in chores) ChoreState.of(chore, today)]
      ..sort(_compare);
    return ChoresOverview({
      for (final status in ChoreStatus.values)
        status: [
          for (final state in states)
            if (state.status == status) state,
        ],
    });
  }

  final Map<ChoreStatus, List<ChoreState>> _byStatus;

  List<ChoreState> withStatus(ChoreStatus status) => _byStatus[status]!;

  bool get isEmpty => _byStatus.values.every((states) => states.isEmpty);

  int get overdueCount => withStatus(ChoreStatus.overdue).length;
  int get doneCount => withStatus(ChoreStatus.doneToday).length;

  /// Tâches du jour et tâches en retard.
  int get remainingCount =>
      overdueCount + withStatus(ChoreStatus.dueToday).length;

  /// Part faite aujourd'hui, entre 0 et 1. Une journée sans tâche est complète.
  double get doneRatio {
    final total = doneCount + remainingCount;
    return total == 0 ? 1 : doneCount / total;
  }

  /// La plus ancienne d'abord, puis par ordre alphabétique.
  static int _compare(ChoreState a, ChoreState b) {
    Day dayOf(ChoreState state) => switch (state.status) {
      ChoreStatus.upcoming => state.nextDay,
      _ => state.dueDay ?? state.nextDay,
    };
    final byDay = dayOf(a).compareTo(dayOf(b));
    return byDay != 0
        ? byDay
        : a.chore.title.toLowerCase().compareTo(b.chore.title.toLowerCase());
  }
}
