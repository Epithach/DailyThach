import 'package:material_ui/material_ui.dart';

import '../../../../core/text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/progress.dart';
import '../../domain/chores_overview.dart';

/// « 3 tâches restantes », avec la part déjà faite.
class ChoresSummary extends StatelessWidget {
  const ChoresSummary(this.overview, {super.key});

  final ChoresOverview overview;

  @override
  Widget build(BuildContext context) {
    final remaining = overview.remainingCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (remaining > 0)
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: formatInt(remaining), style: AppText.display),
                TextSpan(
                  text: remaining == 1
                      ? '  tâche restante'
                      : '  tâches restantes',
                  style: AppText.body.copyWith(color: context.colors.muted),
                ),
              ],
            ),
          )
        else
          Text(
            overview.doneCount > 0
                ? 'Tout est fait pour aujourd’hui'
                : 'Rien à faire aujourd’hui',
            style: AppText.sheetTitle,
          ),
        const SizedBox(height: 12),
        ThinProgressBar(value: overview.doneRatio),
      ],
    );
  }
}
