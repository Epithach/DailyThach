import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/chores/data/chore_repository.dart';
import 'package:dailythach/features/chores/domain/chore_status.dart';
import 'package:dailythach/features/chores/domain/repetition.dart';
import 'package:dailythach/features/chores/presentation/chore_texts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../helpers/pump_app.dart';
import 'chores_helpers.dart';

/// Les [count] premières dates d'une répétition, trouvées de proche en proche.
List<Day> _dates(Repetition repetition, Day start, int count) {
  final days = [start];
  while (days.length < count) {
    days.add(repetition.nextAfter(start, days.last));
  }
  return days;
}

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));

  test('tous les 2 jours à partir du 1er : le 3, le 5, le 7', () {
    expect(_dates(const Repetition(2, RepetitionUnit.days), dec(1), 4), [
      dec(1),
      dec(3),
      dec(5),
      dec(7),
    ]);
  });

  test('toutes les 2 semaines garde le même jour de la semaine', () {
    expect(_dates(const Repetition(2, RepetitionUnit.weeks), dec(7), 3), [
      dec(7),
      dec(21),
      Day(2027, 1, 4),
    ]);
  });

  test('le 31 devient le dernier jour des mois trop courts', () {
    expect(
      _dates(const Repetition(1, RepetitionUnit.months), Day(2026, 12, 31), 5),
      [
        Day(2026, 12, 31),
        Day(2027, 1, 31),
        Day(2027, 2, 28),
        Day(2027, 3, 31),
        Day(2027, 4, 30),
      ],
    );
  });

  test('la dernière date prévue est juste avant la suivante', () {
    const monthly = Repetition(1, RepetitionUnit.months);
    final start = Day(2026, 12, 31);
    expect(monthly.lastUntil(start, Day(2026, 12, 30)), isNull);
    expect(monthly.lastUntil(start, Day(2027, 2, 27)), Day(2027, 1, 31));
    expect(monthly.lastUntil(start, Day(2027, 2, 28)), Day(2027, 2, 28));
    expect(monthly.nextAfter(start, Day(2026, 12, 1)), start);
  });

  test('une tâche oubliée plusieurs fois n’apparaît qu’une fois', () {
    final state = ChoreState.of(chore(start: dec(1), every: 4), dec(16));
    expect(state.status, ChoreStatus.overdue);
    expect(state.dueDay, dec(13));
  });

  test('chaque rythme a son texte', () {
    String label(int every, RepetitionUnit unit) =>
        chore(every: every, unit: unit, start: dec(7)).repetitionLabel;
    expect(label(1, RepetitionUnit.days), 'Tous les jours');
    expect(label(3, RepetitionUnit.days), 'Tous les 3 jours');
    expect(label(1, RepetitionUnit.weeks), 'Tous les lundis');
    expect(label(2, RepetitionUnit.weeks), 'Toutes les 2 semaines');
    expect(label(1, RepetitionUnit.months), 'Tous les mois');
    expect(label(6, RepetitionUnit.months), 'Tous les 6 mois');
  });

  testWidgets('choisir « tous les X », avec X au moins égal à 1', (
    tester,
  ) async {
    final container = await pumpApp(tester, location: '/menage');
    await tester.tapAndSettle(find.byTooltip('Ajouter une tâche'));
    await tester.fill('Titre', 'Détartrer la bouilloire');
    await tester.tapAndSettle(find.text('Tous les X'));
    expect(find.text('2'), findsOneWidget);
    for (final invalid in ['0', '']) {
      await tester.fill('Tous les', invalid);
      await tester.tapAndSettle(find.text('Ajouter la tâche'));
      expect(find.text('Au moins 1.'), findsOneWidget);
    }
    await tester.fill('Tous les', '3');
    await tester.tapAndSettle(find.text('jours'));
    await tester.tapAndSettle(find.text('mois').last);
    await tester.tapAndSettle(find.text('Ajouter la tâche'));
    expect(
      container.read(choresProvider).requireValue.single.repetition,
      const Repetition(3, RepetitionUnit.months),
    );
    expect(find.text('Tous les 3 mois'), findsOneWidget);
  });
}
