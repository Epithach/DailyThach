import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../data/chore_repository.dart';
import '../../domain/chore.dart';

/// Ajout d'un descriptif à une tâche qui n'en a pas.
class DescriptionSheet extends ConsumerStatefulWidget {
  const DescriptionSheet(this.chore, {super.key});

  final Chore chore;

  @override
  ConsumerState<DescriptionSheet> createState() => _DescriptionSheetState();
}

class _DescriptionSheetState extends ConsumerState<DescriptionSheet> {
  final _description = TextEditingController();

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    await ref
        .read(choreRepositoryProvider)
        .save(widget.chore.copyWith(description: _description.text.trim()));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => AppSheet(
    title: 'Descriptif',
    actions: [PillButton(label: 'Enregistrer', onPressed: _submit)],
    children: [
      AppTextField(
        label: 'Comment faire ?',
        controller: _description,
        autofocus: true,
        maxLines: 8,
      ),
    ],
  );
}
