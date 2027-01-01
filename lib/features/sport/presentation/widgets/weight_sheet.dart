import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/day.dart';
import '../../../../core/time/today.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../data/weight_repository.dart';
import '../../domain/kilos.dart';
import '../../domain/weight_entry.dart';

/// Saisie du poids d'un jour, aujourd'hui par défaut.
class WeightSheet extends ConsumerStatefulWidget {
  const WeightSheet({this.day, super.key});

  final Day? day;

  @override
  ConsumerState<WeightSheet> createState() => _WeightSheetState();
}

class _WeightSheetState extends ConsumerState<WeightSheet> {
  late Day _day = widget.day ?? ref.read(todayProvider);
  late final _weight = TextEditingController(text: _savedWeight());
  String? _error;

  WeightEntry? get _saved => ref
      .read(weightsProvider)
      .value
      ?.where((entry) => entry.day == _day)
      .firstOrNull;

  String _savedWeight() => switch (_saved) {
    final entry? => gramsToInput(entry.grams),
    null => '',
  };

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final grams = parseKilos(_weight.text, maxDecimals: 1) ?? 0;
    if (grams == 0) {
      setState(() => _error = 'Saisis un poids, comme 72,4.');
      return;
    }
    await ref
        .read(weightRepositoryProvider)
        .save(WeightEntry(day: _day, grams: grams));
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final repository = ref.read(weightRepositoryProvider);
    final confirmed = await confirmDeletion(
      context,
      title: 'Supprimer le relevé ?',
      message: 'Le poids du ${_day.dayMonthLabel} sera effacé.',
    );
    if (!confirmed) return;
    await repository.delete(_day.toIso());
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    return AppSheet(
      title: 'Mon poids',
      actions: [
        Row(
          spacing: 10,
          children: [
            if (_saved != null)
              Expanded(
                child: PillButton(
                  label: 'Supprimer',
                  icon: LucideIcons.trash2,
                  tone: ButtonTone.danger,
                  expand: true,
                  onPressed: _delete,
                ),
              ),
            Expanded(
              child: PillButton(
                label: 'Enregistrer',
                expand: true,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ],
      children: [
        DateField(
          label: 'Jour',
          value: _day,
          text: _day.relativeLabel(today),
          firstDay: today.addMonths(-120),
          lastDay: today,
          onChanged: (day) => setState(() {
            _day = day;
            _error = null;
            _weight.text = _savedWeight();
          }),
        ),
        const SizedBox(height: 10),
        AppTextField(
          label: 'Poids',
          controller: _weight,
          suffix: 'kg',
          hint: '0,0',
          large: true,
          autofocus: true,
          error: _error,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
            LengthLimitingTextInputFormatter(5),
          ],
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() => _error = null),
        ),
        const SizedBox(height: 12),
        Text(
          'Un seul relevé par jour : le nouveau remplace l’ancien.',
          style: AppText.small.copyWith(color: context.colors.muted),
        ),
      ],
    );
  }
}
