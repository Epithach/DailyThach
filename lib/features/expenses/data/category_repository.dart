import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/category.dart';
import '../domain/movement.dart';

final categoriesProvider = Provider<List<Category>>((ref) => defaultCategories);

final categoryByIdProvider = Provider.family<Category?, String?>((ref, id) {
  for (final category in ref.watch(categoriesProvider)) {
    if (category.id == id) return category;
  }
  return null;
});

/// Catégories proposées pour une dépense ou pour une rentrée.
final categoriesOfTypeProvider = Provider.family<List<Category>, MovementType>(
  (ref, type) => [
    for (final category in ref.watch(categoriesProvider))
      if (category.type == type) category,
  ],
);
