import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/today.dart';
import '../../../../core/widgets/list_row.dart';
import '../../domain/chore_status.dart';
import '../chore_texts.dart';

class ChoreRow extends ConsumerWidget {
  const ChoreRow(this.state, {super.key});

  final ChoreState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chore = state.chore;
    return ListRow(
      title: chore.title,
      titleColor: state.status == ChoreStatus.doneToday
          ? context.colors.muted
          : null,
      subtitle: [
        if (state.status == ChoreStatus.overdue)
          'Prévue ${state.dueDay!.longLabel}',
        chore.repetitionLabel,
      ].join(' · '),
      trailing: state.status == ChoreStatus.upcoming
          ? Text(
              state.nextDay.nextLabel(ref.watch(todayProvider)),
              style: AppText.small.copyWith(fontWeight: FontWeight.w500),
            )
          : null,
    );
  }
}
