import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_page.dart';
import '../../domain/muscle_load.dart';
import '../../domain/sport_day.dart';
import '../../sport_routes.dart';
import '../body/body_map.dart';

/// Schéma du corps sur la page Sport. Un appui ouvre le détail.
class MusclesSection extends StatelessWidget {
  const MusclesSection(this.day, {super.key});

  final SportDay day;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      onTap: () => context.go(SportPaths.muscles),
      child: Column(
        children: [
          SectionTitle(
            'Muscles travaillés',
            trailing: Icon(
              LucideIcons.chevronRight,
              size: 20,
              color: context.colors.muted,
            ),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 250),
            child: BodyMap(loads: muscleLoads(day.exercises)),
          ),
          const SizedBox(height: 14),
          const LoadLegend(),
        ],
      ),
    ),
  );
}
