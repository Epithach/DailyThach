import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../expenses/expenses_routes.dart';
import 'home_block.dart';

/// Argent encore disponible ce mois-ci (chiffres : US 83).
class MoneyBlock extends StatelessWidget {
  const MoneyBlock({super.key});

  @override
  Widget build(BuildContext context) => EmptyHomeBlock(
    icon: LucideIcons.wallet,
    title: 'Argent disponible',
    message:
        'Ajoute ton salaire pour voir combien tu peux dépenser ce mois-ci.',
    actionLabel: 'Ajouter une rentrée',
    onStart: () => context.go(ExpensesPaths.home),
  );
}
