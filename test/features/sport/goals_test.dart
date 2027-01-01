import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/sport/data/sport_repository.dart';
import 'package:dailythach/features/sport/domain/exercise_type.dart';
import 'package:dailythach/features/sport/domain/sport_goals.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'sport_helpers.dart';

SportGoals _goals(int steps) =>
    SportGoals(steps: steps, minutes: SportGoals.defaults.minutes);

void main() {
  group('objectifs en vigueur un jour donné', () {
    final history = [
      (from: Day(2026, 12, 16), goals: _goals(10000)),
      (from: Day(2026, 12, 10), goals: _goals(6000)),
    ];

    test('le nouvel objectif vaut dès son jour et pour la suite', () {
      expect(goalsOn(Day(2026, 12, 16), history).steps, 10000);
      expect(goalsOn(Day(2027, 3, 1), history).steps, 10000);
    });

    test('les jours passés gardent le leur', () {
      expect(goalsOn(Day(2026, 12, 15), history).steps, 6000);
      expect(goalsOn(Day(2026, 12, 9), history), SportGoals.defaults);
    });
  });

  test('des durées absentes des données prennent la valeur par défaut', () {
    final goals = SportGoals.fromJson({'steps': 5000});
    expect(goals.minutesFor(ExerciseType.strength), 30);
  });

  testWidgets('modifier l’objectif de pas', (tester) async {
    final container = await pumpApp(tester, location: '/sport');
    expect(findNumber('pas sur 8 000'), findsOneWidget);
    await tester.tapAndSettle(find.byTooltip('Mes objectifs'));
    await tester.tapAndSettle(find.byTooltip('Pas : plus'));
    await tester.tapAndSettle(find.text('Enregistrer'));
    expect(findNumber('pas sur 8 500'), findsOneWidget);
    expect(
      container.read(sportDayProvider(Day(2026, 12, 15))).value?.goals.steps,
      8000,
    );
  });

  testWidgets('un objectif de 0 pas est refusé', (tester) async {
    await pumpApp(tester, location: '/sport/objectifs');
    await tester.enterText(find.byKey(const Key('objectif-Pas')), '0');
    await tester.tapAndSettle(find.text('Enregistrer'));
    expect(find.text('L’objectif doit dépasser 0.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('objectif-Pas')), '6500');
    await tester.tapAndSettle(find.text('Enregistrer'));
    expect(findNumber('pas sur 6 500'), findsOneWidget);
  });
}
