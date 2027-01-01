import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/time/day.dart';
import '../../../core/time/today.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/buttons.dart';
import '../../chores/chores_routes.dart';
import '../../expenses/expenses_routes.dart';
import '../../settings/settings_routes.dart';
import '../../sport/sport_routes.dart';
import 'blocks/chores_block.dart';
import 'blocks/home_block.dart';
import 'blocks/money_block.dart';
import 'blocks/sport_block.dart';

/// Résumé de la journée. Chaque bloc lit lui-même les données de son domaine.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final divider = AppDivider(space: HomeBlock.spacing(context));
    return AppPage(
      header: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                today.longLabel.capitalized,
                style: AppText.heading.copyWith(
                  fontWeight: FontWeight.w500,
                  color: context.colors.muted,
                ),
              ),
            ),
          ),
          CircleButton(
            icon: LucideIcons.settings,
            label: 'Paramètres',
            onPressed: () => context.go(SettingsPaths.home),
          ),
        ],
      ),
      children: [
        SizedBox(height: HomeBlock.spacing(context)),
        const HomeBlockLink(
          path: ExpensesPaths.home,
          label: 'Ouvrir les dépenses',
          child: MoneyBlock(),
        ),
        divider,
        const HomeBlockLink(
          path: SportPaths.home,
          label: 'Ouvrir le sport',
          child: SportBlock(),
        ),
        divider,
        const HomeBlockLink(
          path: ChoresPaths.home,
          label: 'Ouvrir le ménage',
          child: ChoresBlock(),
        ),
      ],
    );
  }
}
