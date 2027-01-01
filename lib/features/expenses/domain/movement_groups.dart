import '../../../core/time/day.dart';
import 'movement.dart';

typedef DayGroup = ({Day day, List<Movement> movements});

/// Regroupe par jour des mouvements déjà triés par date.
List<DayGroup> groupByDay(List<Movement> movements) {
  final groups = <DayGroup>[];
  for (final movement in movements) {
    if (groups.isEmpty || groups.last.day != movement.day) {
      groups.add((day: movement.day, movements: []));
    }
    groups.last.movements.add(movement);
  }
  return groups;
}
