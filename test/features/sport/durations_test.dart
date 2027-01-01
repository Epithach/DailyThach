import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/sport/data/sport_repository.dart';
import 'package:dailythach/features/sport/domain/exercise_type.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'sport_helpers.dart';

const _large = Size(390, 1100);

int _minutes(ProviderContainer container, Day day, ExerciseType type) =>
    container.read(sportDayProvider(day)).requireValue.goals.minutesFor(type);

void main() {
  testWidgets('régler une durée pour chaque type d’exo', (tester) async {
    final container = await pumpApp(
      tester,
      location: '/sport/objectifs',
      size: _large,
    );
    await tester.tapAndSettle(find.byTooltip('Renforcement : plus'));
    await tester.tapAndSettle(find.byTooltip('Mobilité : moins'));
    await tester.enterText(find.byKey(const Key('objectif-Cardio')), '42');
    await tester.tapAndSettle(find.text('Enregistrer'));

    expect(find.text('0 / 35 min'), findsOneWidget);
    expect(find.text('0 / 5 min'), findsOneWidget);
    expect(find.text('0 / 42 min'), findsOneWidget);
    // Demain garde le nouveau réglage, hier l'ancien.
    expect(_minutes(container, Day(2026, 12, 17), ExerciseType.strength), 35);
    expect(_minutes(container, Day(2026, 12, 15), ExerciseType.strength), 30);
  });

  testWidgets('0 minute signifie rien à faire', (tester) async {
    await pumpApp(tester, location: '/sport/objectifs', size: _large);
    // 10 minutes par défaut. Un appui de trop ne passe pas sous zéro.
    for (var i = 0; i < 3; i++) {
      await tester.tapAndSettle(find.byTooltip('Mobilité : moins'));
    }
    await tester.tapAndSettle(find.text('Enregistrer'));
    expect(find.text('Rien à faire'), findsOneWidget);
    await tester.tapAndSettle(find.text('Mobilité'));
    expect(findNumber('rien à faire aujourd’hui'), findsOneWidget);
  });
}
