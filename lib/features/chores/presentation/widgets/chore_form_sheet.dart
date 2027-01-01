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

/// Saisie d'une tâche ménagère.
class ChoreFormSheet extends ConsumerStatefulWidget {
  const ChoreFormSheet({super.key});

  @override
  ConsumerState<ChoreFormSheet> createState() => _ChoreFormSheetState();
}

class _ChoreFormSheetState extends ConsumerState<ChoreFormSheet> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  late Day _start = ref.read(todayProvider);

  /// `null` tant que le nombre saisi n'est pas valide.
  Repetition? _repetition = const Repetition.daily();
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
    await ref
        .read(choreRepositoryProvider)
        .save(
          Chore(
            id: newId(),
            title: title,
            start: _start,
            repetition: repetition,
            description: _description.text.trim(),
          ),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    return AppSheet(
      title: 'Nouvelle tâche',
      actions: [PillButton(label: 'Ajouter la tâche', onPressed: _submit)],
      children: [
        AppTextField(
          label: 'Titre',
          controller: _title,
          autofocus: true,
          error: _titleError,
          onChanged: (_) => setState(() => _titleError = null),
        ),
        const SizedBox(height: 10),
        RepetitionFields(
          initial: const Repetition.daily(),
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
          firstDay: today.addMonths(-24),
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
