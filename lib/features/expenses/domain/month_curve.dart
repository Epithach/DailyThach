import 'dart:math' as math;

import '../../../core/time/day.dart';
import 'month_summary.dart';
import 'movement.dart';

/// Valeur cumulée à la fin de chaque jour : la case 0 est le 1er du mois.
///
/// Un mois passé va jusqu'au dernier jour. Le mois en cours s'arrête à
/// [today], ou au dernier mouvement s'il est daté plus loin : on ne trace pas
/// une ligne plate dans le futur.
List<int> monthCurve({
  required Iterable<Movement> movements,
  required Month month,
  required MonthView view,
  required Day today,
}) {
  final changes = List.filled(month.length, 0);
  var lastDay = month.contains(today) ? today.day : month.length;
  for (final movement in movements) {
    if (!month.contains(movement.day)) continue;
    lastDay = math.max(lastDay, movement.day.day);
    changes[movement.day.day - 1] += MonthSummary.of([movement]).valueFor(view);
  }
  var total = 0;
  return [for (final change in changes.take(lastDay)) total += change];
}
