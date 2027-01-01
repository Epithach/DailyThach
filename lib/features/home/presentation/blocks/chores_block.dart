import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../chores/chores_routes.dart';
import 'home_block.dart';

/// Tâches ménagères restantes (chiffres : US 81).
class ChoresBlock extends StatelessWidget {
  const ChoresBlock({super.key});

  @override
  Widget build(BuildContext context) => EmptyHomeBlock(
    icon: LucideIcons.sparkles,
    title: 'Ménage',
    message: 'Note ta première tâche et le rythme auquel elle revient.',
    actionLabel: 'Ajouter une tâche',
    onStart: () => context.go(ChoresPaths.home),
  );
}
