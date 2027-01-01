import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/core/widgets/check_mark.dart';
import 'package:dailythach/features/expenses/data/movement_repository.dart';
import 'package:dailythach/features/expenses/domain/movement.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'expenses_helpers.dart';

const _path = '/depenses/detail/expense/2026-12';

void main() {
  List<Movement> saved(ProviderContainer container) =>
      container.read(movementsProvider).requireValue;

  final movements = [
    movement(
      id: 'restaurant',
      cents: 3250,
      title: 'Restaurant',
      counterparty: 'Chez Lucie',
      note: 'Midi',
      categoryId: 'leisure',
      day: Day(2026, 12, 7),
    ),
    movement(id: 'cinema', cents: 1100, title: 'Cinéma'),
    movement(id: 'courses', cents: 3850),
  ];

  testWidgets('tous les champs se modifient', (tester) async {
    final container = await pumpApp(
      tester,
      location: _path,
      seed: seedMovements([movements.first]),
    );
    await tester.tapAndSettle(find.text('Restaurant'));
    await tester.fill('Montant', '40');
    await tester.fill('Titre', 'Dîner');
    await tester.fill('Bénéficiaire', 'Le Port');
    await tester.fill('Descriptif', 'Soir');
    await tester.tapAndSettle(find.text('7 déc. 2026'));
    await tester.tapAndSettle(find.text('8'));
    await tester.tapAndSettle(find.text('OK'));
    await tester.tapAndSettle(find.text('Sorties'));
    await tester.tapAndSettle(find.text('Cadeaux').last);
    await tester.tapAndSettle(find.text('Enregistrer'));

    expect(saved(container).single.toJson(), {
      ...movements.first.toJson(),
      'amountCents': 4000,
      'title': 'Dîner',
      'counterparty': 'Le Port',
      'note': 'Soir',
      'day': '2026-12-08',
      'categoryId': 'gifts',
    });
  });

  testWidgets('dupliquer crée un second mouvement daté du jour', (
    tester,
  ) async {
    final container = await pumpApp(
      tester,
      location: _path,
      seed: seedMovements([movements.first]),
    );
    await tester.tapAndSettle(find.text('Restaurant'));
    await tester.tapAndSettle(find.text('Dupliquer'));
    expect(find.text('Nouvelle dépense'), findsOneWidget);
    await tester.tapAndSettle(find.text('Ajouter la dépense'));

    final [copy, original] = saved(container);
    expect(original.toJson(), movements.first.toJson());
    expect(copy.id, isNot(original.id));
    expect(copy.day, Day(2026, 12, 16));
    expect(copy.counterparty, 'Chez Lucie');
    expect(copy.categoryId, 'leisure');
  });

  testWidgets('la suppression demande une confirmation', (tester) async {
    final container = await pumpApp(
      tester,
      location: _path,
      seed: seedMovements(movements),
    );
    await tester.tapAndSettle(find.text('Restaurant'));
    await tester.tapAndSettle(find.text('Supprimer'));
    await tester.tapAndSettle(find.text('Annuler'));
    expect(saved(container), hasLength(3));

    await tester.tapAndSettle(find.text('Supprimer'));
    await tester.tapAndSettle(find.text('Supprimer').last);
    expect(saved(container).map((m) => m.id), isNot(contains('restaurant')));
    expect(saved(container), hasLength(2));
  });

  testWidgets('un appui long sélectionne plusieurs mouvements à supprimer', (
    tester,
  ) async {
    final container = await pumpApp(
      tester,
      location: _path,
      seed: seedMovements(movements),
    );
    await tester.longPress(find.text('Courses'));
    await tester.settle();
    await tester.tapAndSettle(find.text('Cinéma'));
    expect(find.text('2 sélectionnées'), findsOneWidget);
    expect(findAmount('49,50 € au total'), findsOneWidget);

    await tester.tapAndSettle(find.text('Supprimer 2 dépenses'));
    await tester.tapAndSettle(find.text('Supprimer'));
    expect(saved(container).map((m) => m.id), ['restaurant']);
    expect(find.byType(CheckMark), findsNothing);
  });

  testWidgets('le retour annule la sélection sans quitter la page', (
    tester,
  ) async {
    await pumpApp(tester, location: _path, seed: seedMovements(movements));
    await tester.longPress(find.text('Courses'));
    await tester.settle();
    await tester.tapAndSettle(find.byTooltip('Retour'));
    expect(find.byType(CheckMark), findsNothing);
    expect(find.text('3 dépenses'), findsOneWidget);
  });
}
