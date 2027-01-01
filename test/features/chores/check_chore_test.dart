import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/core/widgets/check_mark.dart';
import 'package:dailythach/features/chores/data/chore_repository.dart';
import 'package:dailythach/features/chores/domain/chore_status.dart';
import 'package:dailythach/features/chores/domain/repetition.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'chores_helpers.dart';

void main() {
  test('décocher retire seulement le jour demandé', () {
    final done = chore(done: {dec(15)}).withCompletion(dec(16), isDone: true);
    expect(done.completedDays, {dec(15), dec(16)});
    final undone = done.withCompletion(dec(16), isDone: false);
    expect(undone.completedDays, {dec(15)});
  });

  testWidgets('cocher une tâche en retard, puis la décocher', (tester) async {
    await pumpApp(
      tester,
      location: '/menage',
      seed: seedChores([
        chore(title: 'Vitres', start: dec(14), unit: RepetitionUnit.weeks),
      ]),
    );
    expect(find.text('En retard'), findsOneWidget);

    await tester.tapAndSettle(find.byType(CheckMark));
    expect(find.text('Faites aujourd’hui'), findsOneWidget);
    expect(find.text('Tout est fait pour aujourd’hui'), findsOneWidget);

    await tester.tapAndSettle(find.byType(CheckMark));
    expect(find.text('En retard'), findsOneWidget);
  });

  testWidgets('seules les tâches du jour et en retard ont une case', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: '/menage',
      size: const Size(390, 1200),
      seed: seedChores(sampleChores()),
    );
    // Deux à faire et une faite. La tâche à venir n'en a pas.
    expect(find.byType(CheckMark), findsNWidgets(3));
  });

  test('la case est de nouveau vide à la date suivante', () {
    final done = chore(start: dec(16), every: 2, done: {dec(16)});
    ChoreStatus on(Day day) => ChoreState.of(done, day).status;
    expect(on(dec(16)), ChoreStatus.doneToday);
    expect(on(dec(17)), ChoreStatus.upcoming);
    expect(on(dec(18)), ChoreStatus.dueToday);
  });

  testWidgets('la case cochée est gardée en base', (tester) async {
    final container = await pumpApp(
      tester,
      location: '/menage',
      seed: seedChores([chore()]),
    );
    await tester.tapAndSettle(find.byType(CheckMark));
    final saved = await tester.runAsync(
      () => container.read(choreRepositoryProvider).readAll(),
    );
    expect(saved!.single.completedDays, {dec(16)});
  });
}
