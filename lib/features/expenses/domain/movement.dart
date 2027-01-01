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
    this.recurrenceId,
    this.labelIds = const {},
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
    recurrenceId: json['recurrenceId'] as String?,
    labelIds: {...?(json['labelIds'] as List?)?.cast<String>()},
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

  /// Règle mensuelle qui a créé ce mouvement.
  final String? recurrenceId;
  final Set<String> labelIds;

  Movement withCategory(String? id) => _copy(categoryId: () => id);

  Movement withRecurrence(String? id) => _copy(recurrenceId: () => id);

  /// Le même mouvement, un autre jour.
  Movement copyAs({required String id, required Day day}) =>
      _copy(id: id, day: day);

  // Une fonction plutôt qu'une valeur pour les champs facultatifs : on
  // distingue ainsi « ne change pas » de « mets à null ».
  Movement _copy({
    String? id,
    Day? day,
    String? Function()? categoryId,
    String? Function()? recurrenceId,
  }) => Movement(
    id: id ?? this.id,
    type: type,
    amountCents: amountCents,
    title: title,
    day: day ?? this.day,
    counterparty: counterparty,
    note: note,
    categoryId: categoryId == null ? this.categoryId : categoryId(),
    recurrenceId: recurrenceId == null ? this.recurrenceId : recurrenceId(),
    labelIds: labelIds,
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
    'recurrenceId': recurrenceId,
    'labelIds': labelIds.toList(),
  };
}
