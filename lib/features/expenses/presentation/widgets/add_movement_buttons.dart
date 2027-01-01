import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/buttons.dart';
import 'movement_form_sheet.dart';

class AddMovementButtons extends StatelessWidget {
  const AddMovementButtons({super.key});

  @override
  Widget build(BuildContext context) => PillButton(
    label: 'Ajouter une dépense',
    icon: LucideIcons.plus,
    expand: true,
    onPressed: () =>
        showAppSheet<void>(context, (context) => const MovementFormSheet()),
  );
}
