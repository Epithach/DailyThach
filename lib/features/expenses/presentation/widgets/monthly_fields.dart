import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/day.dart';
import '../../../../core/widgets/fields.dart';

/// Case « Mensuel », jour du mois et date de fin facultative.
class MonthlyFields extends StatelessWidget {
  const MonthlyFields({
    required this.isMonthly,
    required this.onMonthlyChanged,
    required this.wasMonthly,
    required this.dayOfMonth,
    required this.onDayOfMonthChanged,
    required this.firstDay,
    required this.endDay,
    required this.onEndDayChanged,
    super.key,
  });

  final bool isMonthly;
  final ValueChanged<bool> onMonthlyChanged;

  /// Le mouvement est déjà mensuel : décocher arrête la récurrence.
  final bool wasMonthly;
  final int dayOfMonth;
  final ValueChanged<int> onDayOfMonthChanged;
  final Day firstDay;
  final Day? endDay;
  final ValueChanged<Day?> onEndDayChanged;

  @override
  Widget build(BuildContext context) {
    final muted = AppText.caption.copyWith(color: context.colors.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckField(
          label: 'Mensuel',
          value: isMonthly,
          onChanged: onMonthlyChanged,
        ),
        if (isMonthly) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Expanded(
                child: ChoiceField<int>(
                  label: 'Jour du mois',
                  value: dayOfMonth,
                  options: {
                    for (var day = 1; day <= 31; day++)
                      day: day == 1 ? 'Le 1er' : 'Le $day',
                  },
                  onChanged: onDayOfMonthChanged,
                ),
              ),
              Expanded(
                child: DateField(
                  label: 'Fin',
                  value: endDay ?? firstDay.addMonths(12),
                  text: endDay?.shortLabel ?? 'Jamais',
                  firstDay: firstDay,
                  lastDay: firstDay.addMonths(12 * 50),
                  onChanged: onEndDayChanged,
                ),
              ),
            ],
          ),
          if (endDay != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => onEndDayChanged(null),
                child: const Text('Retirer la date de fin'),
              ),
            ),
          if (dayOfMonth > 28)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Les mois plus courts utilisent leur dernier jour.',
                style: muted,
              ),
            ),
        ] else if (wasMonthly)
          Text(
            'La récurrence s’arrête. Les mouvements déjà ajoutés restent.',
            style: muted,
          ),
      ],
    );
  }
}
