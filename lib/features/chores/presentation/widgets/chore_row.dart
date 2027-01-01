import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/today.dart';
import '../../../../core/widgets/check_mark.dart';
import '../../../../core/widgets/list_row.dart';
import '../../chores_routes.dart';
import '../../data/chore_repository.dart';
import '../../domain/chore_status.dart';
import '../chore_texts.dart';

class ChoreRow extends ConsumerWidget {
  const ChoreRow(this.state, {super.key});

  final ChoreState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chore = state.chore;
    final today = ref.watch(todayProvider);
    final isDone = state.status == ChoreStatus.doneToday;
    return ListRow(
      title: chore.title,
      onTap: () => context.go(ChoresPaths.chore(chore.id)),
      leading: state.status == ChoreStatus.upcoming
          ? null
          : _ChoreCheck(
              title: chore.title,
              isDone: isDone,
              onPressed: () => ref
                  .read(choreRepositoryProvider)
                  .save(chore.withCompletion(today, isDone: !isDone)),
            ),
      titleColor: isDone ? context.colors.muted : null,
      subtitle: [
        if (state.status == ChoreStatus.overdue)
          'Prévue ${state.dueDay!.longLabel}',
        chore.repetitionLabel,
      ].join(' · '),
      trailing: state.status == ChoreStatus.upcoming
          ? Text(
              state.nextDay.nextLabel(today),
              style: AppText.small.copyWith(fontWeight: FontWeight.w500),
            )
          : null,
    );
  }
}

/// Case à cocher. La zone tactile est plus large que le rond.
class _ChoreCheck extends StatelessWidget {
  const _ChoreCheck({
    required this.title,
    required this.isDone,
    required this.onPressed,
  });

  final String title;
  final bool isDone;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    checked: isDone,
    label: title,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onPressed();
      },
      child: SizedBox(
        width: 28,
        height: 44,
        child: Center(child: CheckMark(checked: isDone)),
      ),
    ),
  );
}
