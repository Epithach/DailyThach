import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/day.dart';
import '../../domain/chore.dart';
import '../chore_texts.dart';

/// Mois avec les jours prévus d'une tâche.
class ChoreCalendar extends StatelessWidget {
  const ChoreCalendar({
    required this.chore,
    required this.month,
    required this.today,
    super.key,
  });

  final Chore chore;
  final Month month;
  final Day today;

  @override
  Widget build(BuildContext context) {
    final blanks = month.firstDay.weekday - 1;
    final cells = [
      for (var i = 0; i < blanks; i++) const SizedBox(),
      for (var day = 1; day <= month.length; day++)
        _DayCell(
          day: month.dayAt(day),
          isPlanned: chore.isPlannedOn(month.dayAt(day)),
          isToday: month.dayAt(day) == today,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            month.year == today.year ? month.name.capitalized : month.label,
            style: AppText.heading,
          ),
        ),
        const SizedBox(height: 10),
        _WeekRow([
          for (var i = 0; i < 7; i++)
            Text(
              // 7 décembre 2026 : un lundi.
              '${Day(2026, 12, 7 + i).weekdayName.substring(0, 3)}.',
              style: AppText.caption.copyWith(color: context.colors.muted),
            ),
        ]),
        for (var i = 0; i < cells.length; i += 7)
          _WeekRow([
            for (var j = i; j < i + 7; j++)
              j < cells.length ? cells[j] : const SizedBox(),
          ]),
      ],
    );
  }
}

class _WeekRow extends StatelessWidget {
  const _WeekRow(this.cells);

  final List<Widget> cells;

  @override
  Widget build(BuildContext context) => Row(
    children: [for (final cell in cells) Expanded(child: Center(child: cell))],
  );
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isPlanned,
    required this.isToday,
  });

  final Day day;
  final bool isPlanned;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isFilled = isToday && isPlanned;
    return Semantics(
      container: true,
      label: [
        day.longLabel,
        if (isToday) 'aujourd’hui',
        if (isPlanned) 'prévue',
      ].join(', '),
      excludeSemantics: true,
      child: Container(
        width: 36,
        height: 36,
        margin: const EdgeInsets.symmetric(vertical: 2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isFilled ? colors.ink : (isPlanned ? colors.fill : null),
          border: isToday && !isPlanned
              ? Border.all(color: colors.ink, width: 1.2)
              : null,
        ),
        child: Text(
          '${day.day}',
          style: TextStyle(
            fontSize: 15,
            fontWeight: isPlanned ? FontWeight.w600 : FontWeight.w400,
            color: isFilled
                ? colors.onInk
                : (isPlanned || isToday ? colors.ink : colors.muted),
          ),
        ),
      ),
    );
  }
}
