import 'package:dailythach/features/expenses/data/category_repository.dart';
import 'package:dailythach/features/expenses/data/movement_repository.dart';
import 'package:dailythach/features/expenses/domain/category.dart';
import 'package:dailythach/features/expenses/domain/movement.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import 'expenses_helpers.dart';

Category child(String id, String name, {String parent = 'food'}) => Category(
  id: id,
  name: name,
  icon: 'cart',
  colorIndex: 0,
  type: MovementType.expense,
  parentId: parent,
);

void main() {
  List<CategoryNode> tree(ProviderContainer container) =>
      container.read(categoryTreeProvider(MovementType.expense));
  List<String> names(ProviderContainer container) => [
    for (final node in tree(container)) node.category.name,
  ];
  CategoryNode node(ProviderContainer container, String id) =>
      tree(container).firstWhere((node) => node.category.id == id);

  group('dépôt', () {
    late ProviderContainer container;
    late CategoryRepository repository;
    String? categoryOf(String movementId) => container
        .read(movementsProvider)
        .requireValue
        .firstWhere((m) => m.id == movementId)
        .categoryId;

    setUp(() async {
      container = await createContainer();
      container
        ..listen(categoryTreeProvider(MovementType.expense), (_, _) {})
        ..listen(movementsProvider, (_, _) {});
      repository = container.read(categoryRepositoryProvider);
      await container.read(categoriesProvider.future);
      await repository.save(node(container, 'food').category, [
        child('bakery', 'Boulangerie'),
        child('market', 'Marché'),
      ]);
      await seedMovements([
        movement(id: 'a', categoryId: 'food'),
        movement(id: 'b', categoryId: 'bakery'),
        movement(id: 'c', categoryId: 'housing'),
      ])(container);
      await pumpEventQueue();
    });

    test('une sous-catégorie suit l’icône de sa catégorie', () async {
      final food = node(container, 'food');
      await repository.save(
        food.category.copyWith(icon: 'gift'),
        food.children,
      );
      await pumpEventQueue();
      expect(container.read(categoryByIdProvider('bakery'))!.icon, 'gift');
    });

    test('retirer une sous-catégorie remonte ses mouvements', () async {
      await repository.save(node(container, 'food').category, [
        child('market', 'Marché'),
      ]);
      await pumpEventQueue();
      expect(node(container, 'food').children.single.name, 'Marché');
      expect(categoryOf('b'), 'food');
    });

    test('fusionner déplace les mouvements et les sous-catégories', () async {
      await repository.merge(
        source: node(container, 'food').category,
        target: node(container, 'housing').category,
      );
      await pumpEventQueue();
      expect(names(container), isNot(contains('Alimentation')));
      expect(node(container, 'housing').children.map((c) => c.name), [
        'Boulangerie',
        'Marché',
      ]);
      expect(categoryOf('a'), 'housing');
      expect(categoryOf('b'), 'bakery');
      expect(categoryOf('c'), 'housing');
    });

    test('supprimer garde les mouvements, sans catégorie', () async {
      await repository.delete(node(container, 'food').category);
      await pumpEventQueue();
      expect(container.read(movementsProvider).requireValue, hasLength(3));
      expect(categoryOf('a'), isNull);
      expect(categoryOf('b'), isNull);
      expect(categoryOf('c'), 'housing');
    });

    test('les catégories supprimées ne reviennent pas au lancement', () async {
      for (final node in tree(container)) {
        await repository.delete(node.category);
      }
      container.invalidate(categoriesProvider);
      await pumpEventQueue();
      expect(tree(container), isEmpty);
    });

    test('l’ordre choisi est enregistré', () async {
      final reversed = [
        for (final node in tree(container).reversed) node.category,
      ];
      await repository.reorder(reversed);
      await pumpEventQueue();
      expect(names(container).first, 'Santé');
      expect(names(container).last, 'Alimentation');
    });
  });

  testWidgets('créer une catégorie avec icône, couleur et sous-catégorie', (
    tester,
  ) async {
    final container = await pumpApp(tester, location: '/depenses');
    await tester.tapAndSettle(find.byTooltip('Catégories'));
    await tester.tapAndSettle(find.byTooltip('Ajouter une catégorie'));
    await tester.tapAndSettle(find.text('Créer la catégorie'));
    expect(find.text('Saisis un nom.'), findsOneWidget);

    await tester.fill('Nom', 'Animaux');
    await tester.tapAndSettle(find.byKey(const ValueKey('icone-dog')));
    await tester.tapAndSettle(find.bySemanticsLabel('Violet'));
    await tester.tapAndSettle(find.text('Ajouter'));
    await tester.enterText(find.byType(TextField).last, 'Vétérinaire');
    await tester.pump();
    await tester.tapAndSettle(find.text('Valider'));
    await tester.tapAndSettle(find.text('Créer la catégorie'));

    final created = tree(container).last;
    expect(created.category.name, 'Animaux');
    expect(created.category.icon, 'dog');
    expect(created.category.colorIndex, 4);
    expect(created.children.single.name, 'Vétérinaire');
    expect(find.text('Vétérinaire'), findsOneWidget);
  });

  testWidgets('modifier, fusionner et supprimer depuis la fiche', (
    tester,
  ) async {
    final container = await pumpApp(
      tester,
      location: '/depenses/categories',
      seed: seedMovements([movement(categoryId: 'leisure')]),
    );
    await tester.tapAndSettle(find.text('Sorties'));
    await tester.fill('Nom', 'Loisirs');
    await tester.tapAndSettle(find.text('Enregistrer'));
    expect(names(container), contains('Loisirs'));

    await tester.tapAndSettle(find.text('Loisirs'));
    await tester.tapAndSettle(find.text('Fusionner'));
    await tester.tapAndSettle(find.text('Cadeaux').last);
    await tester.tapAndSettle(find.text('Fusionner avec Cadeaux'));
    expect(names(container), isNot(contains('Loisirs')));
    expect(
      container.read(movementsProvider).requireValue.single.categoryId,
      'gifts',
    );

    await tester.tapAndSettle(find.text('Cadeaux'));
    await tester.tapAndSettle(find.text('Supprimer'));
    await tester.tapAndSettle(find.text('Supprimer').last);
    expect(names(container), isNot(contains('Cadeaux')));
  });

  testWidgets('faire glisser une catégorie change son ordre', (tester) async {
    final container = await pumpApp(tester, location: '/depenses/categories');
    final handle = tester.getCenter(
      find.byIcon(LucideIcons.gripVertical).first,
    );
    final gesture = await tester.startGesture(handle);
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(0, 10));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.settle();
    expect(names(container).first, 'Logement');
    expect(names(container), contains('Alimentation'));
  });

  testWidgets('une sous-catégorie se choisit dans le formulaire', (
    tester,
  ) async {
    final container = await pumpApp(
      tester,
      location: '/depenses',
      seed: (container) async {
        final repository = container.read(categoryRepositoryProvider);
        await repository.watchAll().first;
        await repository.save(defaultCategories.first, [
          child('bakery', 'Boulangerie'),
        ]);
      },
    );
    await tester.tapAndSettle(find.text('Dépense'));
    await tester.fill('Montant', '2');
    await tester.fill('Titre', 'Pain');
    await tester.tapAndSettle(find.text('Aucune'));
    await tester.tapAndSettle(find.text('Alimentation › Boulangerie').last);
    await tester.tapAndSettle(find.text('Ajouter la dépense'));
    expect(
      container.read(movementsProvider).requireValue.single.categoryId,
      'bakery',
    );
  });
}
