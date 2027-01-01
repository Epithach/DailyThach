import '../../../core/time/day.dart';

/// Somme à garder de côté à la fin d'un mois.
class SavingsGoal {
  const SavingsGoal({required this.month, required this.cents});

  factory SavingsGoal.fromJson(Map<String, Object?> json) => SavingsGoal(
    month: Month.parse(json['month']! as String),
    cents: json['cents']! as int,
  );

  final Month month;
  final int cents;

  Map<String, Object?> toJson() => {'month': month.toIso(), 'cents': cents};
}
