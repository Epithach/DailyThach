import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/day.dart';
import '../../domain/repetition.dart';

/// Aperçu des premières dates, pour vérifier qu'une tâche alterne bien avec une
/// autre avant de l'enregistrer.
class NextDates extends StatelessWidget {
  const NextDates({required this.repetition, required this.start, super.key});

  final Repetition repetition;
  final Day start;

  static const _count = 5;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: Row(
      children: [
        Text(
          'Prochaines dates',
          style: AppText.small.copyWith(color: context.colors.muted),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Row(
              spacing: 18,
              children: [
                for (var index = 0; index < _count; index++)
                  Text(
                    _label(repetition.occurrence(start, index)),
                    style: AppText.small.copyWith(fontWeight: FontWeight.w600),
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  /// « 3 », ou « 3 janv. » quand la date change de mois.
  String _label(Day day) {
    final number = day.day == 1 ? '1er' : '${day.day}';
    if (Month.of(day) == Month.of(start)) return number;
    return '$number ${DateFormat('MMM', 'fr_FR').format(day.toDateTime())}';
  }
}
