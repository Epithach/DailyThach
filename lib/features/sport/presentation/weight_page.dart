import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/time/day.dart';
import '../../../core/time/today.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/list_row.dart';
import '../../../core/widgets/load_error.dart';
import '../data/weight_repository.dart';
import '../domain/weight_entry.dart';
import 'sport_texts.dart';
import 'widgets/big_value.dart';
import 'widgets/weight_chart.dart';
import 'widgets/weight_sheet.dart';

/// Dernier poids, évolution et liste des relevés.
class WeightPage extends ConsumerWidget {
  const WeightPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    void open([Day? day]) =>
        showAppSheet<void>(context, (context) => WeightSheet(day: day));
    return AppPage(
      title: 'Mon poids',
      actions: [
        CircleButton(
          icon: LucideIcons.plus,
          label: 'Ajouter un relevé',
          tone: ButtonTone.primary,
          onPressed: open,
        ),
      ],
      children: switch (ref.watch(weightsProvider)) {
        AsyncError() => const [LoadError()],
        AsyncValue(value: final entries?) when entries.isEmpty => [
          EmptyState(
            icon: LucideIcons.scale,
            title: 'Aucun relevé pour l’instant',
            message: 'Ajoute ton poids du jour pour commencer le suivi.',
            action: PillButton(
              label: 'Ajouter un relevé',
              icon: LucideIcons.plus,
              onPressed: open,
            ),
          ),
        ],
        AsyncValue(value: final entries?) => [
          const SizedBox(height: 16),
          BigValue(
            value: formatWeight(entries.first.grams),
            details: entries.first.dayLabel(today),
          ),
          const SizedBox(height: 16),
          WeightChart(entries),
          const SizedBox(height: 12),
          for (final entry in entries)
            ListRow(
              key: ValueKey(entry.day.toIso()),
              title: entry.day.relativeLabel(today),
              trailing: Text(
                formatWeight(entry.grams),
                style: AppText.body.copyWith(fontWeight: FontWeight.w500),
              ),
              onTap: () => open(entry.day),
            ),
        ],
        _ => const [],
      },
    );
  }
}

extension on WeightEntry {
  /// « aujourd'hui », « hier », ou « le 14 décembre ».
  String dayLabel(Day today) => day.differenceInDays(today) >= -1
      ? day.relativeLabel(today).toLowerCase()
      : 'le ${day.dayMonthLabel}';
}
