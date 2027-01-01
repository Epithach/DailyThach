import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/time/day.dart';
import '../../../core/time/today.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/load_error.dart';
import '../data/chore_repository.dart';
import '../domain/chore_status.dart';
import '../domain/chores_overview.dart';
import 'chore_texts.dart';
import 'widgets/chore_form_sheet.dart';
import 'widgets/chore_row.dart';
import 'widgets/chores_summary.dart';

/// Toutes les tâches ménagères, rangées par statut.
class ChoresPage extends ConsumerWidget {
  const ChoresPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void add() =>
        showAppSheet<void>(context, (context) => const ChoreFormSheet());
    return AppPage(
      title: 'Ménage',
      subtitle: ref.watch(todayProvider).longLabel.capitalized,
      actions: [
        CircleButton(
          icon: LucideIcons.plus,
          label: 'Ajouter une tâche',
          tone: ButtonTone.primary,
          onPressed: add,
        ),
      ],
      children: switch (ref.watch(choresOverviewProvider)) {
        AsyncValue(hasError: true) => const [LoadError()],
        AsyncValue(:final value?) when value.isEmpty => [
          EmptyState(
            icon: LucideIcons.sparkles,
            title: 'Aucune tâche pour l’instant',
            message: 'Ajoute la première, par exemple l’aspirateur tous les 2 jours.',
            action: PillButton(
              label: 'Ajouter une tâche',
              icon: LucideIcons.plus,
              onPressed: add,
            ),
          ),
        ],
        AsyncValue(:final value?) => [
          const SizedBox(height: 20),
          ChoresSummary(value),
          for (final status in ChoreStatus.values)
            if (value.withStatus(status).isNotEmpty)
              _Section(status: status, overview: value),
        ],
        _ => const [],
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.status, required this.overview});

  final ChoreStatus status;
  final ChoresOverview overview;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 26),
      SectionTitle(
        status.sectionTitle,
        color: status == ChoreStatus.overdue ? context.colors.danger : null,
      ),
      for (final state in overview.withStatus(status))
        ChoreRow(state, key: ValueKey(state.chore.id)),
    ],
  );
}
