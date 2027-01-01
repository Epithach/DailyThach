import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/time/day.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/buttons.dart';
import '../../domain/movement.dart';
import 'movement_form_sheet.dart';

/// Boutons « + Dépense » et « + Rentrée », côte à côte.
class AddMovementButtons extends StatelessWidget {
  const AddMovementButtons({required this.month, super.key});

  final Month month;

  @override
  Widget build(BuildContext context) {
    void open(MovementType type) => showAppSheet<void>(
      context,
      (context) => MovementFormSheet(type: type, month: month),
    );
    return Row(
      spacing: 10,
      children: [
        Expanded(
          child: Semantics(
            hint: 'Ajouter une dépense',
            child: PillButton(
              label: 'Dépense',
              icon: LucideIcons.plus,
              expand: true,
              onPressed: () => open(MovementType.expense),
            ),
          ),
        ),
        Expanded(
          child: Semantics(
            hint: 'Ajouter une rentrée',
            child: PillButton(
              label: 'Rentrée',
              icon: LucideIcons.plus,
              tone: ButtonTone.soft,
              expand: true,
              onPressed: () => open(MovementType.income),
            ),
          ),
        ),
      ],
    );
  }
}
