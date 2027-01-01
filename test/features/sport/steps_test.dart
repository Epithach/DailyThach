import 'dart:io';

import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/sport/data/sport_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'sport_helpers.dart';

void main() {
  testWidgets('saisir le total du jour, puis le remplacer', (tester) async {
    await pumpApp(tester, location: '/sport');
    await tester.tapAndSettle(find.text('Saisir mes pas'));
    await tester.tapAndSettle(find.text('Enregistrer'));
    expect(find.text('Saisis un nombre de pas.'), findsOneWidget);
    await tester.fill('Total du jour', '5240');
    await tester.tapAndSettle(find.text('Enregistrer'));
    expect(findNumber('5 240'), findsOneWidget);

    // Un appui sur les pas ouvre la même fenêtre. 0 est accepté.
    await tester.tapAndSettle(findNumber('5 240'));
    await tester.fill('Total du jour', '0');
    await tester.tapAndSettle(find.text('Enregistrer'));
    expect(findNumber('5 240'), findsNothing);
  });

  testWidgets('seuls les chiffres sont acceptés', (tester) async {
    await pumpApp(tester, location: '/sport');
    await tester.tapAndSettle(find.text('Saisir mes pas'));
    await tester.fill('Total du jour', '-12,5');
    await tester.tapAndSettle(find.text('Enregistrer'));
    expect(find.text('125'), findsOneWidget);
  });

  testWidgets('corriger les pas d’un jour passé', (tester) async {
    final container = await pumpApp(
      tester,
      location: '/sport',
      seed: seedSport(steps: 5240),
    );
    await tester.tapAndSettle(find.text('Saisir mes pas'));
    await tester.tapAndSettle(find.text('Jour'));
    await tester.tapAndSettle(find.text('14'));
    await tester.tapAndSettle(find.text('OK'));
    expect(find.text('Lundi 14 décembre'), findsOneWidget);
    // Le total du mercredi ne doit pas être repris pour le lundi.
    expect(find.text('5240'), findsNothing);
    await tester.fill('Total du jour', '9000');
    await tester.tapAndSettle(find.text('Enregistrer'));

    int steps(Day day) =>
        container.read(sportDayProvider(day)).requireValue.steps;
    expect(steps(Day(2026, 12, 14)), 9000);
    expect(steps(wednesday), 5240);
  });

  test('l’app ne demande aucun accès aux capteurs', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect(plist, isNot(contains('NSHealth')));
    expect(plist, isNot(contains('NSMotionUsageDescription')));
  });
}
