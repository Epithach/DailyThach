import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/chores/domain/chore.dart';
import 'package:dailythach/features/chores/domain/chore_status.dart';
import 'package:dailythach/features/chores/domain/chores_overview.dart';
import 'package:dailythach/features/chores/domain/repetition.dart';
import 'package:flutter_test/flutter_test.dart';

import 'chores_helpers.dart';

ChoreStatus _status(Chore chore, Day today) =>
    ChoreState.of(chore, today).status;

void main() {
  test('une tâche n’a qu’un statut, celui du jour', () {
    final weekly = chore(start: dec(7), unit: RepetitionUnit.weeks);
    expect(_status(weekly, dec(6)), ChoreStatus.upcoming);
    expect(_status(weekly, dec(7)), ChoreStatus.dueToday);
    expect(_status(weekly, dec(8)), ChoreStatus.overdue);
    expect(_status(weekly, dec(14)), ChoreStatus.dueToday);
  });

  test('faite aujourd’hui, puis à venir le lendemain', () {
    final done = chore(start: dec(14), every: 7, done: {dec(16)});
    expect(_status(done, dec(16)), ChoreStatus.doneToday);
    expect(_status(done, dec(17)), ChoreStatus.upcoming);
    expect(ChoreState.of(done, dec(17)).nextDay, dec(21));
    expect(_status(done, dec(21)), ChoreStatus.dueToday);
  });

  test('le résumé compte les tâches du jour et en retard', () {
    final overview = ChoresOverview.of(sampleChores(), dec(16));
    expect(overview.remainingCount, 2);
    expect(overview.overdueCount, 1);
    expect(overview.doneCount, 1);
    expect(overview.doneRatio, closeTo(1 / 3, .001));
  });

  test('une journée sans tâche est complète', () {
    final overview = ChoresOverview.of([chore(start: dec(20))], dec(16));
    expect(overview.remainingCount, 0);
    expect(overview.doneRatio, 1);
  });
}
