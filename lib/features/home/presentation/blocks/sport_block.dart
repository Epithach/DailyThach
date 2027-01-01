import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../sport/sport_routes.dart';
import 'home_block.dart';

/// Sport qu'il reste à faire aujourd'hui (chiffres : US 82).
class SportBlock extends StatelessWidget {
  const SportBlock({super.key});

  @override
  Widget build(BuildContext context) => EmptyHomeBlock(
    icon: LucideIcons.dumbbell,
    title: 'Sport restant',
    message: 'Choisis ton nombre de pas et la durée de tes exos.',
    actionLabel: 'Commencer le sport',
    onStart: () => context.go(SportPaths.home),
  );
}
