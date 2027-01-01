import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/expenses/data/movement_repository.dart';
import 'package:dailythach/features/expenses/domain/movement.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Mois des tests : décembre 2026.
const december = Month(2026, 12);

var _count = 0;

Movement movement({
  String? id,
  MovementType type = MovementType.expense,
  int cents = 1000,
  String title = 'Courses',
  Day? day,
  String counterparty = '',
  String note = '',
  String? categoryId,
  Set<String> labelIds = const {},
}) => Movement(
  id: id ?? 'm${(_count++).toString().padLeft(4, '0')}',
  type: type,
  amountCents: cents,
  title: title,
  day: day ?? Day(2026, 12, 16),
  counterparty: counterparty,
  note: note,
  categoryId: categoryId,
  labelIds: labelIds,
);

Movement income({int cents = 200000, String title = 'Salaire', Day? day}) =>
    movement(type: MovementType.income, cents: cents, title: title, day: day);

/// Remplit la base pour `pumpApp(seed: ...)`.
Future<void> Function(ProviderContainer) seedMovements(
  List<Movement> movements,
) => (container) async {
  for (final item in movements) {
    await container.read(movementRepositoryProvider).save(item);
  }
};

/// Trouve un montant, quelles que soient les espaces insécables.
Finder findAmount(String text) => find.byWidgetPredicate((widget) {
  final data = textOf(widget);
  return data != null && data.replaceAll(RegExp('[\u00A0\u202F]'), ' ') == text;
}, description: 'montant « $text »');

String? textOf(Widget widget) =>
    widget is Text ? widget.data ?? widget.textSpan?.toPlainText() : null;
