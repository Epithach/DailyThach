import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/core/time/today.dart';
import 'package:dailythach/features/chores/data/chore_repository.dart';
import 'package:dailythach/features/chores/domain/chore_status.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'chores_helpers.dart';

void main() {
  testWidgets('chaque tâche est rangée sous son statut', (tester) async {
    await pumpApp(
      tester,
      location: '/menage',
      size: const Size(390, 1200),
      seed: seedChores(sampleChores()),
    );
    final positions = [
      'En retard',
      'Nettoyer la salle de bain',
      'À faire aujourd’hui',
      'Passer la serpillière',
      'Faites aujourd’hui',
      'Faire la vaisselle',
      'À venir',
      'Passer l’aspirateur',
    ].map((text) => tester.getTopLeft(find.text(text)).dy).toList();
    expect(positions, [...positions]..sort());
    expect(find.textContaining('2  tâches restantes'), findsOneWidget);
    expect(
      find.text('Prévue lundi 14 décembre · Tous les lundis'),
      findsOneWidget,
    );
    expect(find.text('Demain'), findsOneWidget);
  });

  testWidgets('les statuts suivent la base et le changement de jour', (
    tester,
  ) async {
    var now = testNow;
    final container = await pumpApp(
      tester,
      location: '/menage',
      seed: seedChores([chore(title: 'Arroser', start: dec(16), every: 3)]),
      clock: () => now,
    );
    expect(find.text('À faire aujourd’hui'), findsOneWidget);

    await tester.runAsync(
      () => container
          .read(choreRepositoryProvider)
          .save(
            chore(title: 'Arroser', start: dec(16), every: 3, done: {dec(16)}),
          ),
    );
    await tester.settle();
    expect(find.text('Faites aujourd’hui'), findsOneWidget);

    now = DateTime(2026, 12, 17, 8);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.settle();
    expect(find.text('À venir'), findsOneWidget);
    expect(find.text('Sam. 19 déc.'), findsOneWidget);
    expect(
      container
          .read(choresOverviewProvider)
          .requireValue
          .withStatus(ChoreStatus.upcoming),
      hasLength(1),
    );
    expect(container.read(todayProvider), Day(2026, 12, 17));
  });

  testWidgets('sans tâche, la page invite à en ajouter une', (tester) async {
    await pumpApp(tester, location: '/menage');
    expect(find.text('Aucune tâche pour l’instant'), findsOneWidget);
    await tester.tapAndSettle(find.text('Ajouter une tâche'));
    expect(find.text('Nouvelle tâche'), findsOneWidget);
  });
}
