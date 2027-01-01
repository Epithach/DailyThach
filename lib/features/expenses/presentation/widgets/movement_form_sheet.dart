import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money/money.dart';
import '../../../../core/storage/new_id.dart';
import '../../../../core/time/day.dart';
import '../../../../core/time/today.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../data/category_repository.dart';
import '../../data/movement_repository.dart';
import '../../domain/movement.dart';
import '../movement_texts.dart';

/// Petite fenêtre de saisie d'une dépense ou d'une rentrée.
class MovementFormSheet extends ConsumerStatefulWidget {
  const MovementFormSheet({required this.type, super.key});

  final MovementType type;

  @override
  ConsumerState<MovementFormSheet> createState() => _MovementFormSheetState();
}

class _MovementFormSheetState extends ConsumerState<MovementFormSheet> {
  final _amount = TextEditingController();
  final _title = TextEditingController();
  final _counterparty = TextEditingController();
  final _note = TextEditingController();
  late Day _day = ref.read(todayProvider);
  String? _categoryId;

  /// Les erreurs n'apparaissent qu'après un premier essai de validation.
  bool _submitted = false;

  @override
  void dispose() {
    _amount.dispose();
    _title.dispose();
    _counterparty.dispose();
    _note.dispose();
    super.dispose();
  }

  int get _amountCents => parseEuros(_amount.text) ?? 0;

  String? get _amountError => _submitted && _amountCents <= 0
      ? 'Saisis un montant supérieur à 0.'
      : null;

  String? get _titleError =>
      _submitted && _title.text.trim().isEmpty ? 'Saisis un titre.' : null;

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (_amountError != null || _titleError != null) return;
    await ref
        .read(movementRepositoryProvider)
        .save(
          Movement(
            id: newId(),
            type: widget.type,
            amountCents: _amountCents,
            title: _title.text.trim(),
            day: _day,
            counterparty: _counterparty.text.trim(),
            note: _note.text.trim(),
            categoryId: _categoryId,
          ),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final categories = ref.watch(categoriesOfTypeProvider(widget.type));
    final texts = MovementTexts.of(widget.type);
    return AppSheet(
      title: texts.newTitle,
      actions: [PillButton(label: texts.addLabel, onPressed: _submit)],
      children: [
        AppTextField(
          label: 'Montant',
          controller: _amount,
          large: true,
          autofocus: true,
          hint: '0',
          suffix: '€',
          error: _amountError,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 10),
        AppTextField(
          label: 'Titre',
          controller: _title,
          error: _titleError,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 10),
        _FieldRow(
          left: AppTextField(
            label: texts.counterparty,
            controller: _counterparty,
          ),
          right: DateField(
            label: 'Date',
            value: _day,
            firstDay: Day(2000, 1, 1),
            lastDay: Month.of(today).lastDay,
            onChanged: (day) => setState(() => _day = day),
          ),
        ),
        const SizedBox(height: 10),
        _FieldRow(
          left: ChoiceField<String?>(
            label: 'Catégorie',
            value: _categoryId,
            options: {
              null: 'Aucune',
              for (final category in categories) category.id: category.name,
            },
            onChanged: (id) => setState(() => _categoryId = id),
          ),
          right: AppTextField(
            label: 'Descriptif',
            controller: _note,
            maxLength: Movement.maxNoteLength,
            textInputAction: TextInputAction.done,
          ),
        ),
      ],
    );
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 10,
    children: [
      Expanded(child: left),
      Expanded(child: right),
    ],
  );
}
