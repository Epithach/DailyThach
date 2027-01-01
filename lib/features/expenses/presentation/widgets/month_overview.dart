import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money/money.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/day.dart';
import '../../../../core/widgets/segmented_control.dart';
import '../../data/movement_repository.dart';
import '../../domain/month_summary.dart';

/// Choix du sélecteur, gardé d'un mois à l'autre.
final monthViewProvider = NotifierProvider<MonthViewNotifier, MonthView>(
  MonthViewNotifier.new,
);

class MonthViewNotifier extends Notifier<MonthView> {
  @override
  MonthView build() => MonthView.balance;

  void select(MonthView view) => state = view;
}

/// Sélecteur solde, dépenses ou rentrées, avec la valeur correspondante.
class MonthOverview extends ConsumerWidget {
  const MonthOverview({required this.month, super.key});

  final Month month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(monthViewProvider);
    final summary = ref.watch(monthSummaryProvider(month));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedControl(
          options: {for (final view in MonthView.values) view: view.label},
          selected: view,
          onChanged: ref.read(monthViewProvider.notifier).select,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(
                '${view.label} du mois',
                style: AppText.body.copyWith(color: context.colors.muted),
              ),
            ),
            Text(
              formatEuros(summary.valueFor(view)),
              key: const Key('valeur-du-mois'),
              style: AppText.strong.copyWith(fontSize: 20),
            ),
          ],
        ),
      ],
    );
  }
}
