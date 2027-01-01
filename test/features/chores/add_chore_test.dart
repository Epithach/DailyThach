import 'package:dailythach/features/chores/data/chore_repository.dart';
import 'package:dailythach/features/chores/domain/repetition.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'chores_helpers.dart';

void main() {
  testWidgets('ajouter une tâche avec tous ses champs', (tester) async {
    final container = await pumpApp(tester, location: '/menage');
    await tester.tapAndSettle(find.byTooltip('Ajouter une tâche'));
    await tester.fill('Titre', ' Changer les draps ');
    await tester.tapAndSettle(find.text('Tous les X'));
    await tester.fill('Tous les', '1');
    await tester.tapAndSettle(find.text('jours'));
    await tester.tapAndSettle(find.text('semaines').last);
    await tester.tapAndSettle(find.text('Première fois'));
    await tester.tapAndSettle(find.text('20'));
    await tester.tapAndSettle(find.text('OK'));
    expect(find.text('Dimanche 20 décembre'), findsOneWidget);
    await tester.fill('Descriptif (facultatif)', 'À 60 °C.\nSans adoucissant.');
    await tester.tapAndSettle(find.text('Ajouter la tâche'));

    final saved = container.read(choresProvider).requireValue.single;
    expect(saved.title, 'Changer les draps');
    expect(saved.repetition, const Repetition(1, RepetitionUnit.weeks));
    expect(saved.start, dec(20));
    expect(saved.description, 'À 60 °C.\nSans adoucissant.');
    expect(find.text('À venir'), findsOneWidget);
    expect(find.text('Tous les dimanches'), findsOneWidget);
  });

  testWidgets('le titre est obligatoire, la date du jour est proposée', (
    tester,
  ) async {
    await pumpApp(tester, location: '/menage');
    await tester.tapAndSettle(find.byTooltip('Ajouter une tâche'));
    expect(find.text('Aujourd’hui'), findsOneWidget);
    await tester.tapAndSettle(find.text('Ajouter la tâche'));
    expect(find.text('Saisis un titre.'), findsOneWidget);

    await tester.fill('Titre', 'Vaisselle');
    await tester.tapAndSettle(find.text('Ajouter la tâche'));
    expect(find.text('À faire aujourd’hui'), findsOneWidget);
    expect(find.text('Vaisselle'), findsOneWidget);
  });
}
