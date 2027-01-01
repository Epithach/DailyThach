import 'movement.dart';

/// Catégorie d'un mouvement, comme « Alimentation ».
///
/// Une sous-catégorie est une catégorie qui a un [parentId]. Elle reprend
/// l'icône et la couleur de sa catégorie.
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.colorIndex,
    required this.type,
    this.position = 0,
    this.parentId,
  });

  factory Category.fromJson(Map<String, Object?> json) => Category(
    id: json['id']! as String,
    name: json['name']! as String,
    icon: json['icon']! as String,
    colorIndex: json['colorIndex']! as int,
    type: MovementType.values.byName(json['type']! as String),
    position: json['position'] as int? ?? 0,
    parentId: json['parentId'] as String?,
  );

  final String id;
  final String name;

  /// Clé dans `categoryIcons`.
  final String icon;

  /// Position dans `TagColors`.
  final int colorIndex;
  final MovementType type;

  /// Ordre d'affichage choisi par l'utilisateur.
  final int position;
  final String? parentId;

  Category copyWith({
    String? name,
    String? icon,
    int? colorIndex,
    int? position,
    String? parentId,
  }) => Category(
    id: id,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    colorIndex: colorIndex ?? this.colorIndex,
    type: type,
    position: position ?? this.position,
    parentId: parentId ?? this.parentId,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'icon': icon,
    'colorIndex': colorIndex,
    'type': type.name,
    'position': position,
    'parentId': parentId,
  };
}

/// Une catégorie et ses sous-catégories, dans l'ordre d'affichage.
typedef CategoryNode = ({Category category, List<Category> children});

List<CategoryNode> buildCategoryTree(
  Iterable<Category> categories,
  MovementType type,
) {
  final sorted = [
    for (final category in categories)
      if (category.type == type) category,
  ]..sort((a, b) => a.position.compareTo(b.position));
  return [
    for (final category in sorted)
      if (category.parentId == null)
        (
          category: category,
          children: [
            for (final child in sorted)
              if (child.parentId == category.id)
                child.copyWith(
                  icon: category.icon,
                  colorIndex: category.colorIndex,
                ),
          ],
        ),
  ];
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
    position: 1,
  ),
  Category(
    id: 'transport',
    name: 'Transport',
    icon: 'bus',
    colorIndex: 2,
    type: MovementType.expense,
    position: 2,
  ),
  Category(
    id: 'leisure',
    name: 'Sorties',
    icon: 'utensils',
    colorIndex: 3,
    type: MovementType.expense,
    position: 3,
  ),
  Category(
    id: 'gifts',
    name: 'Cadeaux',
    icon: 'gift',
    colorIndex: 4,
    type: MovementType.expense,
    position: 4,
  ),
  Category(
    id: 'health',
    name: 'Santé',
    icon: 'pill',
    colorIndex: 5,
    type: MovementType.expense,
    position: 5,
  ),
  Category(
    id: 'salary',
    name: 'Salaire',
    icon: 'briefcase',
    colorIndex: 1,
    type: MovementType.income,
    position: 6,
  ),
  Category(
    id: 'refund',
    name: 'Remboursement',
    icon: 'banknote',
    colorIndex: 0,
    type: MovementType.income,
    position: 7,
  ),
  Category(
    id: 'other-income',
    name: 'Autre rentrée',
    icon: 'piggy',
    colorIndex: 5,
    type: MovementType.income,
    position: 8,
  ),
];
