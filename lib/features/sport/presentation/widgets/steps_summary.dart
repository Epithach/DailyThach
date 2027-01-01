import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/text.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../domain/sport_day.dart';
import 'big_value.dart';
import 'steps_sheet.dart';

/// Pas du jour. Un appui ouvre la saisie.
class StepsSummary extends StatelessWidget {
  const StepsSummary(this.day, {super.key});

  final SportDay day;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      onTap: () => showAppSheet<void>(context, (context) => const StepsSheet()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BigValue(
            value: formatInt(day.steps),
            details: 'pas sur ${formatInt(day.goals.steps)}',
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: Row(
              children: [
                const Icon(LucideIcons.pencil, size: 16),
                const SizedBox(width: 6),
                Text(
                  'Saisir mes pas',
                  style: AppText.strong.copyWith(fontSize: 15),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
