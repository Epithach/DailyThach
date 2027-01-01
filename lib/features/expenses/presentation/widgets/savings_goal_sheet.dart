import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money/money.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/day.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../data/savings_goal_repository.dart';
import '../../domain/savings_goal.dart';

/// Saisie de l'objectif d'économie d'un mois.
class SavingsGoalSheet extends ConsumerStatefulWidget {
  const SavingsGoalSheet({required this.month, super.key});

  final Month month;

  @override
  ConsumerState<SavingsGoalSheet> createState() => _SavingsGoalSheetState();
}

class _SavingsGoalSheetState extends ConsumerState<SavingsGoalSheet> {
  static const _suggestedEuros = [100, 200, 300, 400];

  late final int? _current = ref.read(savingsGoalProvider(widget.month));
  late final _amount = TextEditingController(
    text: _current == null ? '' : centsToInput(_current),
  );
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final cents = parseEuros(_amount.text) ?? 0;
    if (cents == 0) {
      setState(() => _error = 'Saisis un montant.');
      return;
    }
    await ref
        .read(savingsGoalRepositoryProvider)
        .save(SavingsGoal(month: widget.month, cents: cents));
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _remove() async {
    await ref.read(savingsGoalRepositoryProvider).delete(widget.month.toIso());
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final budget = ref.watch(monthBudgetProvider(widget.month));
    final typed = parseEuros(_amount.text) ?? 0;
    final remaining = budget.availableCents + budget.goalCents - typed;
    return AppSheet(
      // « d'avril », « d'août », « d'octobre ».
      title: 'Économies ${_ofMonth(widget.month.name)}',
      actions: [
        PillButton(label: 'Enregistrer', onPressed: _submit),
        if (_current != null)
          PillButton(
            label: 'Retirer l’objectif',
            tone: ButtonTone.danger,
            onPressed: _remove,
          ),
      ],
      children: [
        AppTextField(
          label: 'Montant à garder',
          controller: _amount,
          suffix: '€',
          hint: '0',
          large: true,
          autofocus: true,
          error: _error,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[\d.,\s]')),
          ],
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() => _error = null),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final euros in _suggestedEuros)
              SelectChip(
                label: formatEurosShort(euros * 100),
                selected: typed == euros * 100,
                onPressed: () => setState(() {
                  _error = null;
                  _amount.text = '$euros';
                }),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text(
                'Il te restera à dépenser',
                style: AppText.body.copyWith(color: context.colors.muted),
              ),
            ),
            Text(
              formatEuros(remaining),
              key: const Key('reste-prevu'),
              style: AppText.strong.copyWith(
                color: remaining < 0 ? context.colors.danger : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

String _ofMonth(String name) =>
    'aeiouy'.contains(name[0]) ? 'd’$name' : 'de $name';
