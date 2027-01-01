import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/money.dart';
import '../../../core/text.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/time/day.dart';
import '../../../core/time/today.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/load_error.dart';
import '../data/movement_repository.dart';
import '../domain/movement.dart';
import '../domain/movement_groups.dart';
import 'movement_texts.dart';
import 'widgets/movement_form_sheet.dart';
import 'widgets/movement_row.dart';

/// Détail des dépenses ou des rentrées d'un mois, regroupées par jour.
class MovementListPage extends ConsumerWidget {
  const MovementListPage({required this.type, required this.month, super.key});

  final MovementType type;
  final Month month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final texts = MovementTexts.of(type);
    final muted = AppText.small.copyWith(color: context.colors.muted);
    final movements = [
      for (final movement in ref.watch(monthMovementsProvider(month)))
        if (movement.type == type) movement,
    ];
    final total = movements.fold(0, (sum, m) => sum + m.amountCents);

    void open([Movement? movement]) => showAppSheet<void>(
      context,
      (context) => MovementFormSheet(type: type, initial: movement),
    );

    return AppPage(
      title: texts.listTitle,
      subtitle: month.label,
      actions: [
        CircleButton(
          icon: LucideIcons.plus,
          label: texts.addLabel,
          tone: ButtonTone.primary,
          onPressed: open,
        ),
      ],
      children: [
        if (ref.watch(movementsProvider).hasError)
          const LoadError()
        else ...[
          const SizedBox(height: 12),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 8,
            children: [
              Text(
                formatEuros(total),
                key: const Key('total-de-la-liste'),
                style: AppText.number.copyWith(fontSize: 48),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Text(
                  countLabel(movements.length, texts.singular),
                  style: muted,
                ),
              ),
            ],
          ),
          if (movements.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Text(texts.emptyList, style: muted),
            ),
          for (final group in groupByDay(movements)) ...[
            const SizedBox(height: 20),
            Text(
              group.day.relativeLabel(today),
              style: muted.copyWith(fontWeight: FontWeight.w500),
            ),
            for (final movement in group.movements)
              MovementRow(movement: movement, onTap: () => open(movement)),
          ],
        ],
      ],
    );
  }
}
