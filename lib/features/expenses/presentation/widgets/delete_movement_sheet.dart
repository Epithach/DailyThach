import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money/money.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/buttons.dart';
import '../../domain/movement.dart';
import '../movement_texts.dart';

enum DeleteChoice { onlyThisOne, stopRecurrence }

/// Confirme la suppression d'un mouvement. Pour un mouvement mensuel, demande
/// aussi ce que deviennent les mois suivants. `null` : rien n'est supprimé.
Future<DeleteChoice?> showDeleteMovementSheet(
  BuildContext context, {
  required Movement movement,
  required bool isMonthly,
}) => showAppSheet<DeleteChoice>(context, (context) {
  void close([DeleteChoice? choice]) => Navigator.of(context).pop(choice);
  return AppSheet(
    title: MovementTexts.of(movement.type).deleteTitle,
    actions: [
      if (isMonthly)
        PillButton(
          label: 'Supprimer et arrêter la récurrence',
          tone: ButtonTone.dangerFilled,
          onPressed: () => close(DeleteChoice.stopRecurrence),
        ),
      PillButton(
        label: isMonthly ? 'Supprimer seulement ce mois-ci' : 'Supprimer',
        icon: LucideIcons.trash2,
        tone: isMonthly ? ButtonTone.danger : ButtonTone.dangerFilled,
        onPressed: () => close(DeleteChoice.onlyThisOne),
      ),
      PillButton(label: 'Annuler', tone: ButtonTone.soft, onPressed: close),
    ],
    children: [
      Text(
        '${movement.title}, ${formatEuros(movement.amountCents)}. '
        'Cette suppression est définitive.',
        style: AppText.body,
      ),
    ],
  );
});
