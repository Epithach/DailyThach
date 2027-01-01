import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/buttons.dart';
import '../../settings/settings_routes.dart';

/// Page provisoire : son contenu arrive avec les US du domaine.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Accueil',
    actions: [
      CircleButton(
        icon: LucideIcons.settings,
        label: 'Paramètres',
        onPressed: () => context.go(SettingsPaths.home),
      ),
    ],
  );
}
