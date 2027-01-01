import 'package:dailythach/features/expenses/data/label_repository.dart';
import 'package:dailythach/features/expenses/data/movement_repository.dart';
import 'package:dailythach/features/expenses/domain/label.dart';
import 'package:dailythach/features/expenses/domain/movement.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'expenses_helpers.dart';

Future<void> _seed(ProviderContainer container) async {
  final labels = container.read(labelRepositoryProvider);
  await labels.save(const Label(id: 'e', name: 'Essentiel', colorIndex: 0));
  await labels.save(const Label(id: 'p', name: 'Plaisir', colorIndex: 3));
  await labels.save(const Label(id: 'v', name: 'Vacances', colorIndex: 1));
  await seedMovements([
    movement(cents: 3850, title: 'Marché', labelIds: {'e'}),
    movement(cents: 1100, title: 'Cinéma', labelIds: {'p'}),
    movement(cents: 3250, title: 'Restaurant', labelIds: {'e', 'p'}),
  ])(container);
}

void main() {
  test('un ancien mouvement sans libellé se lit toujours', () {
    final json = movement().toJson()..remove('labelIds');
    expect(Movement.fromJson(json).labelIds, isEmpty);
  });

  testWidgets('créer un libellé et en choisir plusieurs', (tester) async {
    final container = await pumpApp(tester, location: '/depenses', seed: _seed);
    await tester.tapAndSettle(find.text('Dépense'));
    await tester.fill('Montant', '12');
    await tester.fill('Titre', 'Musée');
    await tester.tapAndSettle(find.text('Créer'));
    await tester.tapAndSettle(find.text('Créer le libellé'));
    expect(find.text('Saisis un nom.'), findsOneWidget);
    await tester.fill('Nom', 'vacances');
    await tester.tapAndSettle(find.text('Créer le libellé'));
    expect(find.text('Ce libellé existe déjà.'), findsOneWidget);
    await tester.fill('Nom', 'Culture');
    await tester.tapAndSettle(find.bySemanticsLabel('Vert'));
    await tester.tapAndSettle(find.text('Créer le libellé'));
    await tester.tapAndSettle(find.text('Plaisir'));
    await tester.tapAndSettle(find.text('Ajouter la dépense'));

    final culture = container
        .read(labelsProvider)
        .requireValue
        .firstWhere((label) => label.name == 'Culture');
    expect(culture.colorIndex, 1);
    final saved = container
        .read(movementsProvider)
        .requireValue
        .firstWhere((m) => m.title == 'Musée');
    expect(saved.labelIds, {culture.id, 'p'});
  });

  testWidgets('les libellés s’affichent et filtrent la liste', (tester) async {
    await pumpApp(
      tester,
      location: '/depenses/detail/expense/2026-12',
      seed: _seed,
    );
    // Un filtre, et une étiquette sur deux lignes.
    expect(find.text('Essentiel'), findsNWidgets(3));
    // Un libellé absent du mois n'est pas proposé.
    expect(find.text('Vacances'), findsNothing);

    await tester.tapAndSettle(find.text('Plaisir').first);
    expect(find.text('Marché'), findsNothing);
    expect(find.text('2 dépenses'), findsOneWidget);
    expect(findAmount('43,50 €'), findsOneWidget);

    await tester.tapAndSettle(find.text('Toutes'));
    expect(find.text('3 dépenses'), findsOneWidget);
  });
}
