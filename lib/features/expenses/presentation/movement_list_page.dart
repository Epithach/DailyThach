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
import '../data/label_repository.dart';
import '../data/movement_repository.dart';
import '../domain/label.dart';
import '../domain/movement.dart';
import '../domain/movement_groups.dart';
import 'movement_texts.dart';
import 'widgets/label_filter.dart';
import 'widgets/movement_form_sheet.dart';
import 'widgets/movement_row.dart';

/// Détail des dépenses ou des rentrées d'un mois, regroupées par jour.
class MovementListPage extends ConsumerStatefulWidget {
  const MovementListPage({required this.type, required this.month, super.key});

  final MovementType type;
  final Month month;

  @override
  ConsumerState<MovementListPage> createState() => _MovementListPageState();
}

class _MovementListPageState extends ConsumerState<MovementListPage> {
  final _selectedIds = <String>{};

  /// Libellé qui filtre la liste, ou `null` pour tout voir.
  String? _labelId;

  MovementType get type => widget.type;
  Month get month => widget.month;

  void _toggle(Movement movement) => setState(() {
    if (!_selectedIds.remove(movement.id)) _selectedIds.add(movement.id);
  });

  Future<void> _deleteSelection(List<Movement> selection) async {
    final count = countLabel(selection.length, MovementTexts.of(type).singular);
    final confirmed = await confirmDeletion(
      context,
      title: 'Supprimer $count ?',
      message: 'Cette suppression est définitive.',
    );
    if (!confirmed) return;
    await ref
        .read(movementRepositoryProvider)
        .deleteMany(selection.map((movement) => movement.id));
    if (mounted) setState(_selectedIds.clear);
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final texts = MovementTexts.of(type);
    final muted = AppText.small.copyWith(color: context.colors.muted);
    final ofType = [
      for (final movement in ref.watch(monthMovementsProvider(month)))
        if (movement.type == type) movement,
    ];
    // Seuls les libellés présents ce mois-ci servent à filtrer.
    final usedIds = {for (final m in ofType) ...m.labelIds};
    final labels = [
      for (final label in ref.watch(labelsProvider).value ?? const <Label>[])
        if (usedIds.contains(label.id)) label,
    ];
    final labelId = usedIds.contains(_labelId) ? _labelId : null;
    final movements = [
      for (final movement in ofType)
        if (labelId == null || movement.labelIds.contains(labelId)) movement,
    ];
    final total = movements.fold(0, (sum, m) => sum + m.amountCents);

    final selection = [
      for (final movement in movements)
        if (_selectedIds.contains(movement.id)) movement,
    ];
    final selecting = selection.isNotEmpty;

    void open([Movement? movement]) => showAppSheet<void>(
      context,
      (context) =>
          MovementFormSheet(type: type, month: month, initial: movement),
    );

    return PopScope(
      // En mode sélection, le retour annule la sélection.
      canPop: !selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(_selectedIds.clear);
      },
      child: AppPage(
        title: selecting
            ? countLabel(selection.length, 'sélectionnée')
            : texts.listTitle,
        subtitle: selecting
            ? '${formatEuros(selection.fold(0, (sum, m) => sum + m.amountCents))}'
                  ' au total'
            : month.label,
        bottomBar: selecting
            ? PillButton(
                label:
                    'Supprimer ${countLabel(selection.length, texts.singular)}',
                icon: LucideIcons.trash2,
                tone: ButtonTone.dangerFilled,
                expand: true,
                onPressed: () => _deleteSelection(selection),
              )
            : null,
        actions: [
          if (!selecting)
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
            if (labels.isNotEmpty) ...[
              const SizedBox(height: 10),
              LabelFilter(
                labels: labels,
                selectedId: labelId,
                onChanged: (id) => setState(() => _labelId = id),
              ),
            ],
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
                MovementRow(
                  movement: movement,
                  selected: selecting
                      ? _selectedIds.contains(movement.id)
                      : null,
                  onTap: () => selecting ? _toggle(movement) : open(movement),
                  onLongPress: () => _toggle(movement),
                ),
            ],
          ],
        ],
      ),
    );
  }
}
