import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'app_page.dart';

/// Affiché quand la base ne se lit pas. Sans ce message, l'app montrerait des
/// totaux à zéro, comme si les données n'existaient plus.
class LoadError extends StatelessWidget {
  const LoadError({super.key});

  @override
  Widget build(BuildContext context) => const EmptyState(
    icon: LucideIcons.triangleAlert,
    title: 'Lecture impossible',
    message: 'Tes données n’ont pas pu être lues. Ferme l’app, puis rouvre-la.',
  );
}
