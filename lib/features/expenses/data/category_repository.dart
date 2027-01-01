import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sembast/sembast.dart';

import '../../../core/storage/collection.dart';
import '../../../core/storage/database.dart';
import '../domain/category.dart';
import '../domain/movement.dart';
import '../domain/recurring_rule.dart';
import 'movement_repository.dart';
import 'recurrence_repository.dart';

final categoryRepositoryProvider = Provider(
  (ref) => CategoryRepository(
    ref.watch(databaseProvider),
    ref.watch(movementRepositoryProvider),
    ref.watch(recurrenceRepositoryProvider).rules,
  ),
);

typedef _Classified = ({List<Movement> movements, List<RecurringRule> rules});

/// Enregistre les catégories, et garde les mouvements cohérents avec elles.
class CategoryRepository {
  CategoryRepository(this._database, this._movements, this._rules)
    : _categories = Collection(
        _database,
        'categories',
        idOf: (category) => category.id,
        toJson: (category) => category.toJson(),
        fromJson: Category.fromJson,
      );

  final Database _database;
  final Collection<Movement> _movements;
  final Collection<RecurringRule> _rules;
  final Collection<Category> _categories;

  /// Marque la création des catégories de départ. Sans elle, supprimer toutes
  /// ses catégories les ferait réapparaître au lancement suivant.
  static final _seeded = stringMapStoreFactory
      .store('expenses-meta')
      .record('categories-seeded');

  Stream<List<Category>> watchAll() async* {
    await _seed();
    yield* _categories.watchAll();
  }

  Future<void> _seed() => _database.transaction((transaction) async {
    if (await _seeded.exists(transaction)) return;
    for (final category in defaultCategories) {
      await _categories.save(category, transaction: transaction);
    }
    await _seeded.put(transaction, {'done': true});
  });

  /// Enregistre une catégorie et ses sous-catégories. Les mouvements d'une
  /// sous-catégorie retirée remontent dans la catégorie.
  Future<void> save(Category category, List<Category> children) async {
    final keptIds = {for (final child in children) child.id};
    final removedIds = {
      for (final child in await _childrenOf(category.id))
        if (!keptIds.contains(child.id)) child.id,
    };
    final moved = await _movementsIn(removedIds);
    await _database.transaction((transaction) async {
      await _categories.save(category, transaction: transaction);
      for (final (index, child) in children.indexed) {
        await _categories.save(
          child.copyWith(position: index, parentId: category.id),
          transaction: transaction,
        );
      }
      await _categories.deleteMany(removedIds, transaction: transaction);
      await _assign(moved, category.id, transaction);
    });
  }

  /// Enregistre l'ordre de la liste reçue.
  Future<void> reorder(List<Category> categories) =>
      _database.transaction((transaction) async {
        for (final (index, category) in categories.indexed) {
          await _categories.save(
            category.copyWith(position: index),
            transaction: transaction,
          );
        }
      });

  /// Supprime une catégorie. Ses mouvements restent, sans catégorie.
  Future<void> delete(Category category) async {
    final ids = await _familyIds(category);
    final moved = await _movementsIn(ids);
    await _database.transaction((transaction) async {
      await _categories.deleteMany(ids, transaction: transaction);
      await _assign(moved, null, transaction);
    });
  }

  /// Verse [source] dans [target] : mouvements et sous-catégories compris.
  Future<void> merge({
    required Category source,
    required Category target,
  }) async {
    final moved = await _movementsIn({source.id});
    final children = await _childrenOf(source.id);
    final firstPosition = (await _childrenOf(target.id)).length;
    await _database.transaction((transaction) async {
      for (final (index, child) in children.indexed) {
        await _categories.save(
          child.copyWith(parentId: target.id, position: firstPosition + index),
          transaction: transaction,
        );
      }
      await _assign(moved, target.id, transaction);
      await _categories.delete(source.id, transaction: transaction);
    });
  }

  Future<List<Category>> _childrenOf(String id) async => [
    for (final category in await _categories.readAll())
      if (category.parentId == id) category,
  ]..sort((a, b) => a.position.compareTo(b.position));

  Future<Set<String>> _familyIds(Category category) async => {
    category.id,
    for (final child in await _childrenOf(category.id)) child.id,
  };

  /// Mouvements classés dans ces catégories, et règles qui en créeront.
  Future<_Classified> _movementsIn(Set<String> categoryIds) async => (
    movements: [
      for (final movement in await _movements.readAll())
        if (categoryIds.contains(movement.categoryId)) movement,
    ],
    rules: [
      for (final rule in await _rules.readAll())
        if (categoryIds.contains(rule.template.categoryId)) rule,
    ],
  );

  Future<void> _assign(
    _Classified classified,
    String? categoryId,
    DatabaseClient transaction,
  ) async {
    for (final movement in classified.movements) {
      await _movements.save(
        movement.withCategory(categoryId),
        transaction: transaction,
      );
    }
    for (final rule in classified.rules) {
      await _rules.save(
        rule.copyWith(template: rule.template.withCategory(categoryId)),
        transaction: transaction,
      );
    }
  }
}

final categoriesProvider = StreamProvider<List<Category>>(
  (ref) => ref.watch(categoryRepositoryProvider).watchAll(),
);

/// Catégories et sous-catégories proposées pour un type de mouvement.
final categoryTreeProvider = Provider.family<List<CategoryNode>, MovementType>(
  (ref, type) =>
      buildCategoryTree(ref.watch(categoriesProvider).value ?? const [], type),
);

/// Une catégorie ou une sous-catégorie, avec l'icône et la couleur à afficher.
final categoryByIdProvider = Provider.family<Category?, String?>((ref, id) {
  for (final type in MovementType.values) {
    for (final node in ref.watch(categoryTreeProvider(type))) {
      for (final category in [node.category, ...node.children]) {
        if (category.id == id) return category;
      }
    }
  }
  return null;
});

/// Nombre de mouvements d'une catégorie, sous-catégories comprises.
final categoryUsageProvider = Provider.family<int, CategoryNode>((ref, node) {
  final ids = {node.category.id, for (final child in node.children) child.id};
  final movements = ref.watch(movementsProvider).value ?? const [];
  return movements.where((m) => ids.contains(m.categoryId)).length;
});
