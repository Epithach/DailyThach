import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/storage/new_id.dart';
import '../../../../core/time/day.dart';
import '../../../../core/time/today.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../data/chore_repository.dart';
import '../../domain/chore.dart';
import '../../domain/repetition.dart';
import 'next_dates.dart';
import 'repetition_fields.dart';

/// Saisie d'une nouvelle tâche, ou modification de [initial].
class ChoreFormSheet extends ConsumerStatefulWidget {
  const ChoreFormSheet({this.initial, super.key});

  final Chore? initial;

  @override
  ConsumerState<ChoreFormSheet> createState() => _ChoreFormSheetState();
}

class _ChoreFormSheetState extends ConsumerState<ChoreFormSheet> {
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _description = TextEditingController(
    text: widget.initial?.description,
  );
  late Day _start = widget.initial?.start ?? ref.read(todayProvider);

  /// `null` tant que le nombre saisi n'est pas valide.
  late Repetition? _repetition =
      widget.initial?.repetition ?? const Repetition.daily();
  String? _titleError;
  String? _repetitionError;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _title.text.trim();
    final repetition = _repetition;
    setState(() {
      _titleError = title.isEmpty ? 'Saisis un titre.' : null;
      _repetitionError = repetition == null ? 'Au moins 1.' : null;
    });
    if (title.isEmpty || repetition == null) return;
    // Les jours déjà cochés sont conservés.
    final chore =
        (widget.initial ?? Chore(id: newId(), title: title, start: _start))
            .copyWith(
              title: title,
              start: _start,
              repetition: repetition,
              description: _description.text.trim(),
            );
    await ref.read(choreRepositoryProvider).save(chore);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final isNew = widget.initial == null;
    final firstDay = today.addMonths(-24);
    return AppSheet(
      title: isNew ? 'Nouvelle tâche' : 'Modifier la tâche',
      actions: [
        PillButton(
          label: isNew ? 'Ajouter la tâche' : 'Enregistrer',
          onPressed: _submit,
        ),
      ],
      children: [
        AppTextField(
          label: 'Titre',
          controller: _title,
          autofocus: isNew,
          error: _titleError,
          onChanged: (_) => setState(() => _titleError = null),
        ),
        const SizedBox(height: 10),
        RepetitionFields(
          initial: widget.initial?.repetition ?? const Repetition.daily(),
          error: _repetitionError,
          onChanged: (value) => setState(() {
            _repetition = value;
            _repetitionError = null;
          }),
        ),
        const SizedBox(height: 10),
        DateField(
          label: 'Première fois',
          value: _start,
          text: _start.relativeLabel(today),
          // Une tâche ancienne garde une date de départ acceptée.
          firstDay: _start.isBefore(firstDay) ? _start : firstDay,
          lastDay: today.addMonths(24),
          onChanged: (day) => setState(() => _start = day),
        ),
        if (_repetition case final repetition?) ...[
          const SizedBox(height: 10),
          NextDates(repetition: repetition, start: _start),
        ],
        const SizedBox(height: 10),
        AppTextField(
          label: 'Descriptif (facultatif)',
          controller: _description,
          maxLines: 6,
        ),
      ],
    );
  }
}
