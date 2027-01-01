import 'movement.dart';

/// Catégorie d'un mouvement, comme « Alimentation ».
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.colorIndex,
    required this.type,
  });

  final String id;
  final String name;

  /// Clé dans `categoryIcons`.
  final String icon;

  /// Position dans `TagColors`.
  final int colorIndex;
  final MovementType type;
}

/// Catégories présentes au premier lancement.
const defaultCategories = [
  Category(
    id: 'food',
    name: 'Alimentation',
    icon: 'cart',
    colorIndex: 0,
    type: MovementType.expense,
  ),
  Category(
    id: 'housing',
    name: 'Logement',
    icon: 'house',
    colorIndex: 1,
    type: MovementType.expense,
  ),
  Category(
    id: 'transport',
    name: 'Transport',
    icon: 'bus',
    colorIndex: 2,
    type: MovementType.expense,
  ),
  Category(
    id: 'leisure',
    name: 'Sorties',
    icon: 'utensils',
    colorIndex: 3,
    type: MovementType.expense,
  ),
  Category(
    id: 'gifts',
    name: 'Cadeaux',
    icon: 'gift',
    colorIndex: 4,
    type: MovementType.expense,
  ),
  Category(
    id: 'health',
    name: 'Santé',
    icon: 'pill',
    colorIndex: 5,
    type: MovementType.expense,
  ),
  Category(
    id: 'salary',
    name: 'Salaire',
    icon: 'briefcase',
    colorIndex: 1,
    type: MovementType.income,
  ),
  Category(
    id: 'refund',
    name: 'Remboursement',
    icon: 'banknote',
    colorIndex: 0,
    type: MovementType.income,
  ),
  Category(
    id: 'other-income',
    name: 'Autre rentrée',
    icon: 'piggy',
    colorIndex: 5,
    type: MovementType.income,
  ),
];
