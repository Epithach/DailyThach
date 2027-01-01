import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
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
  const MovementFormSheet({
    required this.type,
    required this.month,
    this.initial,
    super.key,
  });

  final MovementType type;

  /// Mois affiché, dans lequel tombe la date proposée.
  final Month month;

  /// Mouvement à modifier, ou `null` pour en créer un.
  final Movement? initial;

  @override
  ConsumerState<MovementFormSheet> createState() => _MovementFormSheetState();
}

class _MovementFormSheetState extends ConsumerState<MovementFormSheet> {
  /// Mouvement en cours de modification. Devient `null` après « Dupliquer ».
  late Movement? _edited = widget.initial;
  late final _amount = TextEditingController(
    text: switch (widget.initial) {
      null => '',
      final movement => centsToInput(movement.amountCents),
    },
  );
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _counterparty = TextEditingController(
    text: widget.initial?.counterparty,
  );
  late final _note = TextEditingController(text: widget.initial?.note);
  late Day _day = widget.initial?.day ?? _defaultDay;
  late String? _categoryId = widget.initial?.categoryId;

  /// Aujourd'hui, ou le dernier jour d'un mois passé.
  Day get _defaultDay {
    final today = ref.read(todayProvider);
    return widget.month.contains(today) ? today : widget.month.lastDay;
  }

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
            id: _edited?.id ?? newId(),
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

  /// Garde les champs et passe en création, à la date du jour.
  void _duplicate() => setState(() {
    _edited = null;
    _day = ref.read(todayProvider);
  });

  Future<void> _delete() async {
    final movement = _edited!;
    final confirmed = await confirmDeletion(
      context,
      title: MovementTexts.of(widget.type).deleteTitle,
      message:
          '${movement.title}, ${formatEuros(movement.amountCents)}. '
          'Cette suppression est définitive.',
    );
    if (!confirmed) return;
    await ref.read(movementRepositoryProvider).delete(movement.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final categories = ref.watch(categoryTreeProvider(widget.type));
    final texts = MovementTexts.of(widget.type);
    return AppSheet(
      title: _edited == null ? texts.newTitle : texts.editTitle,
      actions: [
        if (_edited != null)
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: PillButton(
                  label: 'Dupliquer',
                  icon: LucideIcons.copy,
                  tone: ButtonTone.soft,
                  expand: true,
                  onPressed: _duplicate,
                ),
              ),
              Expanded(
                child: PillButton(
                  label: 'Supprimer',
                  icon: LucideIcons.trash2,
                  tone: ButtonTone.danger,
                  expand: true,
                  onPressed: _delete,
                ),
              ),
            ],
          ),
        PillButton(
          label: _edited == null ? texts.addLabel : 'Enregistrer',
          onPressed: _submit,
        ),
      ],
      children: [
        AppTextField(
          label: 'Montant',
          controller: _amount,
          large: true,
          autofocus: widget.initial == null,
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
            firstDay: oldestMonth.firstDay,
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
              for (final (:category, :children) in categories) ...{
                category.id: category.name,
                for (final child in children)
                  child.id: '${category.name} › ${child.name}',
              },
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
