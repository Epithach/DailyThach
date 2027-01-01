import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/chores/domain/repetition.dart';
import 'package:dailythach/features/chores/presentation/widgets/chore_calendar.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'chores_helpers.dart';

void main() {
  testWidgets('un appui sur le titre ouvre la fiche complète', (tester) async {
    await pumpApp(
      tester,
      location: '/menage',
      seed: seedChores([
        chore(
          title: 'Passer la serpillière',
          start: dec(2),
          every: 2,
          description: 'Remplir le seau.\nLaisser sécher 15 minutes.',
        ),
      ]),
    );
    await tester.tapAndSettle(find.text('Passer la serpillière'));
    expect(find.text('À faire aujourd’hui'), findsOneWidget);
    expect(
      find.text('Remplir le seau.\nLaisser sécher 15 minutes.'),
      findsOneWidget,
    );
    expect(find.text('Tous les 2 jours'), findsOneWidget);
    expect(find.text('Vendredi 18 décembre'), findsOneWidget);
    await tester.tapAndSettle(find.byTooltip('Retour'));
    expect(find.text('Ménage'), findsWidgets);
  });

  testWidgets('sans descriptif, la fiche propose d’en ajouter un', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: '/menage/tache/draps',
      seed: seedChores([chore(id: 'draps')]),
    );
    await tester.tapAndSettle(find.text('Ajouter un descriptif'));
    await tester.fill('Comment faire ?', 'À 60 °C.');
    await tester.tapAndSettle(find.text('Enregistrer'));
    expect(find.text('À 60 °C.'), findsOneWidget);
    expect(find.text('Ajouter un descriptif'), findsNothing);
  });

  testWidgets('le calendrier marque les jours prévus', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(
      tester,
      location: '/menage/tache/t',
      seed: seedChores([chore(id: 't', start: dec(2), every: 2)]),
    );
    final calendar = find.byType(ChoreCalendar);
    await tester.scrollUntilVisible(
      find.descendant(of: calendar, matching: find.text('18')),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.bySemanticsLabel('vendredi 18 décembre, prévue'), findsOne);
    expect(find.bySemanticsLabel('jeudi 17 décembre'), findsOne);
    expect(
      find.bySemanticsLabel('mercredi 16 décembre, aujourd’hui, prévue'),
      findsOne,
    );
    semantics.dispose();
  });

  testWidgets('une tâche sans date ce mois-ci montre le mois suivant', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: '/menage/tache/t',
      seed: seedChores([
        chore(id: 't', start: dec(1), unit: RepetitionUnit.months),
      ]),
    );
    expect(
      tester.widget<ChoreCalendar>(find.byType(ChoreCalendar)).month,
      const Month(2027, 1),
    );
    expect(find.text('Janvier 2027'), findsOneWidget);
  });

  testWidgets('une adresse inconnue affiche un message', (tester) async {
    await pumpApp(tester, location: '/menage/tache/inconnue');
    expect(find.text('Tâche introuvable'), findsOneWidget);
  });
}
