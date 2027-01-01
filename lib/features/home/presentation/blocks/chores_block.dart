import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/progress.dart';
import '../../../chores/chores_routes.dart';
import '../../../chores/data/chore_repository.dart';
import '../../../chores/domain/chores_overview.dart';
import 'home_block.dart';

/// Tâches ménagères restantes aujourd'hui.
class ChoresBlock extends ConsumerWidget {
  const ChoresBlock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(choresOverviewProvider);
    return switch (overview) {
      AsyncValue(:final value?) when !value.isEmpty => _Remaining(value),
      // Évite d'afficher le bloc vide pendant la lecture de la base.
      AsyncLoading() => const SizedBox(height: 90),
      _ => EmptyHomeBlock(
        icon: LucideIcons.sparkles,
        title: 'Ménage',
        message: 'Note ta première tâche et le rythme auquel elle revient.',
        actionLabel: 'Ajouter une tâche',
        onStart: () => context.go(ChoresPaths.home),
      ),
    };
  }
}

class _Remaining extends StatelessWidget {
  const _Remaining(this.overview);

  final ChoresOverview overview;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final remaining = overview.remainingCount;
    final overdue = overview.overdueCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          'Ménage',
          trailing: Icon(
            LucideIcons.chevronRight,
            size: 20,
            color: colors.muted,
          ),
        ),
        const SizedBox(height: 10),
        if (remaining == 0)
          Row(
            children: [
              const Icon(LucideIcons.check, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Tout est fait pour aujourd’hui',
                  style: AppText.body.copyWith(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(formatInt(remaining), style: AppText.number),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  remaining == 1 ? 'tâche restante' : 'tâches restantes',
                  style: AppText.body,
                ),
              ),
              if (overdue > 0)
                Text(
                  overdue == remaining
                      ? 'en retard'
                      : 'dont ${formatInt(overdue)} en retard',
                  style: AppText.small.copyWith(color: colors.danger),
                ),
            ],
          ),
        const SizedBox(height: 12),
        ThinProgressBar(value: overview.doneRatio, color: colors.ink),
      ],
    );
  }
}
