import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/chores/domain/chore.dart';
import 'package:dailythach/features/chores/domain/chore_status.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'chores_helpers.dart';

/// Jours de [from] à [to] décembre où [chore] est prévue.
List<int> _plannedDays(Chore chore, int from, int to) => [
  for (var day = from; day <= to; day++)
    if (chore.repetition.lastUntil(chore.start, dec(day)) == dec(day)) day,
];

void main() {
  test('aspirateur les jours impairs, serpillère les jours pairs', () {
    final vacuum = chore(start: dec(1), every: 2);
    final mop = chore(start: dec(2), every: 2);
    expect(_plannedDays(vacuum, 1, 6), [1, 3, 5]);
    expect(_plannedDays(mop, 1, 6), [2, 4, 6]);
  });

  test('cocher en retard ne décale pas les dates suivantes', () {
    // Prévue le 3, faite seulement le 4.
    final late = chore(start: dec(1), every: 2, done: {dec(1), dec(4)});
    ChoreState on(Day day) => ChoreState.of(late, day);
    expect(on(dec(4)).status, ChoreStatus.doneToday);
    expect(on(dec(4)).nextDay, dec(5));
    expect(on(dec(5)).status, ChoreStatus.dueToday);
    expect(_plannedDays(late, 1, 7), [1, 3, 5, 7]);
  });

  testWidgets('deux tâches au même rythme, décalées d’un jour', (tester) async {
    await pumpApp(tester, location: '/menage');
    for (final (title, day) in [('Aspirateur', '16'), ('Serpillère', '17')]) {
      await tester.tapAndSettle(find.byTooltip('Ajouter une tâche'));
      await tester.fill('Titre', title);
      await tester.tapAndSettle(find.text('Tous les X'));
      await tester.tapAndSettle(find.text('Première fois'));
      await tester.tapAndSettle(find.text(day).last);
      await tester.tapAndSettle(find.text('OK'));
      if (title == 'Serpillère') {
        // Aperçu : 17, 19, 21, 23, 25.
        for (final next in ['17', '19', '21', '23', '25']) {
          expect(find.text(next), findsOneWidget);
        }
      }
      await tester.tapAndSettle(find.text('Ajouter la tâche'));
    }
    expect(find.text('À faire aujourd’hui'), findsOneWidget);
    expect(find.text('À venir'), findsOneWidget);
    expect(find.text('Demain'), findsOneWidget);
  });
}
