import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/core/time/today.dart';
import 'package:dailythach/features/sport/data/sport_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'sport_helpers.dart';

void main() {
  testWidgets('la page montre les pas et les trois types d’exo', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: '/sport',
      seed: seedSport(steps: 5240, exercises: sampleExercises()),
    );
    expect(findNumber('5 240'), findsOneWidget);
    expect(findNumber('pas sur 8 000'), findsOneWidget);
    expect(find.text('25 / 30 min'), findsOneWidget);
    expect(find.text('0 / 10 min'), findsOneWidget);
    expect(find.text('20 / 20 min'), findsOneWidget);
  });

  testWidgets('un appui sur un bloc ouvre les exos du jour de ce type', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: '/sport',
      seed: seedSport(exercises: sampleExercises()),
    );
    await tester.tapAndSettle(find.text('25 / 30 min'));
    expect(find.text('encore 5 min sur 30'), findsOneWidget);
    expect(find.text('Squat'), findsOneWidget);
    expect(find.text('Vélo'), findsNothing);

    await tester.tapAndSettle(find.byTooltip('Retour'));
    await tester.tapAndSettle(find.text('0 / 10 min'));
    expect(find.text('Aucun exo pour l’instant'), findsOneWidget);
  });

  testWidgets('un nouveau jour repart de zéro et garde la veille', (
    tester,
  ) async {
    var now = testNow;
    final container = await pumpApp(
      tester,
      location: '/sport',
      clock: () => now,
      seed: seedSport(steps: 5240, exercises: sampleExercises()),
    );
    now = DateTime(2026, 12, 17, 8);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.settle();
    expect(find.text('0 / 30 min'), findsOneWidget);
    expect(findNumber('5 240'), findsNothing);

    expect(container.read(todayProvider), Day(2026, 12, 17));
    final yesterday = container.read(sportDayProvider(wednesday)).requireValue;
    expect(yesterday.steps, 5240);
    expect(yesterday.exercises, hasLength(3));
  });
}
