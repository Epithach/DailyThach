import '../../../core/time/day.dart';

/// Premier mois que l'on peut consulter ou saisir.
const oldestMonth = Month(2000, 1);

enum MovementType { expense, income }

/// Une dépense ou une rentrée d'argent.
class Movement {
  const Movement({
    required this.id,
    required this.type,
    required this.amountCents,
    required this.title,
    required this.day,
    this.counterparty = '',
    this.note = '',
    this.categoryId,
  });

  factory Movement.fromJson(Map<String, Object?> json) => Movement(
    id: json['id']! as String,
    type: MovementType.values.byName(json['type']! as String),
    amountCents: json['amountCents']! as int,
    title: json['title']! as String,
    day: Day.parse(json['day']! as String),
    counterparty: json['counterparty'] as String? ?? '',
    note: json['note'] as String? ?? '',
    categoryId: json['categoryId'] as String?,
  );

  /// Longueur maximale du descriptif.
  static const maxNoteLength = 20;

  final String id;
  final MovementType type;

  /// Toujours positif : c'est [type] qui donne le sens.
  final int amountCents;
  final String title;
  final Day day;

  /// Le bénéficiaire d'une dépense, ou la provenance d'une rentrée.
  final String counterparty;
  final String note;
  final String? categoryId;

  Movement withCategory(String? id) => Movement(
    id: this.id,
    type: type,
    amountCents: amountCents,
    title: title,
    day: day,
    counterparty: counterparty,
    note: note,
    categoryId: id,
  );

  bool get isExpense => type == MovementType.expense;

  /// Négatif pour une dépense.
  int get signedCents => isExpense ? -amountCents : amountCents;

  Map<String, Object?> toJson() => {
    'id': id,
    'type': type.name,
    'amountCents': amountCents,
    'title': title,
    'day': day.toIso(),
    'counterparty': counterparty,
    'note': note,
    'categoryId': categoryId,
  };
}
