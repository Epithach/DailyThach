import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/time/day.dart';
import '../../../core/time/today.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/buttons.dart';
import '../chores_routes.dart';
import '../data/chore_repository.dart';
import '../domain/chore.dart';
import '../domain/chore_status.dart';
import 'chore_texts.dart';
import 'widgets/chore_calendar.dart';
import 'widgets/chore_form_sheet.dart';
import 'widgets/description_sheet.dart';

/// Fiche d'une tâche : descriptif, répétition et prochaines dates.
class ChorePage extends ConsumerWidget {
  const ChorePage({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chores = ref.watch(choresProvider);
    final today = ref.watch(todayProvider);
    final chore = chores.value?.where((chore) => chore.id == id).firstOrNull;
    if (chore == null) {
      return AppPage(
        title: 'Tâche',
        children: [
          if (!chores.isLoading)
            const EmptyState(
              icon: LucideIcons.sparkles,
              title: 'Tâche introuvable',
              message: 'Elle a sans doute été supprimée.',
            ),
        ],
      );
    }

    final state = ChoreState.of(chore, today);
    // Le mois en cours, sauf si la tâche n'y revient plus.
    final currentMonth = Month.of(today);
    final month = state.dueDay == today || currentMonth.contains(state.nextDay)
        ? currentMonth
        : Month.of(state.nextDay);
    return AppPage(
      title: chore.title,
      subtitle: state.statusLabel,
      children: [
        const SizedBox(height: 18),
        _Description(chore),
        const SizedBox(height: 18),
        const AppDivider(),
        const SizedBox(height: 18),
        _InfoRow(
          icon: LucideIcons.repeat,
          label: 'Répétition',
          value: chore.repetitionLabel,
        ),
        _InfoRow(
          icon: LucideIcons.calendar,
          label: 'Prochaine date',
          value: state.nextDay.longLabel.capitalized,
        ),
        const SizedBox(height: 22),
        ChoreCalendar(chore: chore, month: month, today: today),
        const SizedBox(height: 24),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: PillButton(
                label: 'Supprimer',
                icon: LucideIcons.trash2,
                tone: ButtonTone.danger,
                expand: true,
                onPressed: () => _delete(context, ref, chore),
              ),
            ),
            Expanded(
              child: PillButton(
                label: 'Modifier',
                icon: LucideIcons.pencil,
                expand: true,
                onPressed: () => showAppSheet<void>(
                  context,
                  (context) => ChoreFormSheet(initial: chore),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

Future<void> _delete(BuildContext context, WidgetRef ref, Chore chore) async {
  final repository = ref.read(choreRepositoryProvider);
  final confirmed = await confirmDeletion(
    context,
    title: 'Supprimer la tâche ?',
    message: '« ${chore.title} » disparaîtra de la page Ménage.',
  );
  if (!confirmed) return;
  if (context.mounted) context.go(ChoresPaths.home);
  await repository.delete(chore.id);
}

class _Description extends StatelessWidget {
  const _Description(this.chore);

  final Chore chore;

  @override
  Widget build(BuildContext context) {
    if (chore.description.isNotEmpty) {
      return SelectableText(
        chore.description,
        style: AppText.body.copyWith(height: 1.55),
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: SelectChip(
        label: 'Ajouter un descriptif',
        icon: LucideIcons.plus,
        selected: false,
        onPressed: () =>
            showAppSheet<void>(context, (context) => DescriptionSheet(chore)),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 64),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.colors.line)),
    ),
    child: Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 14),
        Text(label, style: AppText.strong),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppText.body.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    ),
  );
}
