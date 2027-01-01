import '../../../core/time/day.dart';

enum MovementType { expense, income }

/// Une dépense ou une rentrée d'argent.
class Movement {
  const Movement({
    required this.id,
    required this.type,
    required this.amountCents,
    required this.title,
    required this.day,
  });

  factory Movement.fromJson(Map<String, Object?> json) => Movement(
    id: json['id']! as String,
    type: MovementType.values.byName(json['type']! as String),
    amountCents: json['amountCents']! as int,
    title: json['title']! as String,
    day: Day.parse(json['day']! as String),
  );

  final String id;
  final MovementType type;

  /// Toujours positif : c'est [type] qui donne le sens.
  final int amountCents;
  final String title;
  final Day day;

  bool get isExpense => type == MovementType.expense;

  /// Négatif pour une dépense.
  int get signedCents => isExpense ? -amountCents : amountCents;

  Map<String, Object?> toJson() => {
    'id': id,
    'type': type.name,
    'amountCents': amountCents,
    'title': title,
    'day': day.toIso(),
  };
}
