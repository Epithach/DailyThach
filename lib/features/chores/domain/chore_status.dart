import '../../../core/time/day.dart';
import 'chore.dart';

enum ChoreStatus { overdue, dueToday, doneToday, upcoming }

/// Une tâche vue un jour donné : son statut et ses dates utiles.
class ChoreState {
  const ChoreState({
    required this.chore,
    required this.status,
    required this.dueDay,
    required this.nextDay,
  });

  factory ChoreState.of(Chore chore, Day today) {
    final due = chore.repetition.lastUntil(chore.start, today);
    return ChoreState(
      chore: chore,
      status: _statusOf(chore, due, today),
      dueDay: due,
      nextDay: chore.repetition.nextAfter(chore.start, today),
    );
  }

  final Chore chore;
  final ChoreStatus status;

  /// Dernière date prévue jusqu'à aujourd'hui, `null` si la tâche n'a pas
  /// commencé.
  final Day? dueDay;

  /// Première date prévue après aujourd'hui.
  final Day nextDay;

  bool get isRemaining =>
      status == ChoreStatus.overdue || status == ChoreStatus.dueToday;
}

/// Seule la dernière date prévue compte : une tâche oubliée trois fois
/// n'apparaît qu'une fois.
ChoreStatus _statusOf(Chore chore, Day? due, Day today) {
  if (chore.completedDays.contains(today)) return ChoreStatus.doneToday;
  if (due == null) return ChoreStatus.upcoming;
  final isHandled = chore.completedDays.any((day) => !day.isBefore(due));
  if (isHandled) return ChoreStatus.upcoming;
  return due == today ? ChoreStatus.dueToday : ChoreStatus.overdue;
}
