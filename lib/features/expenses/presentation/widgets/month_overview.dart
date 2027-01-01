import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money/money.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/day.dart';
import '../../../../core/widgets/segmented_control.dart';
import '../../data/movement_repository.dart';
import '../../domain/month_summary.dart';

/// Sélecteur solde, dépenses ou rentrées, avec la valeur correspondante.
class MonthOverview extends ConsumerStatefulWidget {
  const MonthOverview({required this.month, super.key});

  final Month month;

  @override
  ConsumerState<MonthOverview> createState() => _MonthOverviewState();
}

class _MonthOverviewState extends ConsumerState<MonthOverview> {
  MonthView _view = MonthView.balance;

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(monthSummaryProvider(widget.month));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedControl(
          options: {for (final view in MonthView.values) view: view.label},
          selected: _view,
          onChanged: (view) => setState(() => _view = view),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(
                '${_view.label} du mois',
                style: AppText.body.copyWith(color: context.colors.muted),
              ),
            ),
            Text(
              formatEuros(summary.valueFor(_view)),
              key: const Key('valeur-du-mois'),
              style: AppText.strong.copyWith(fontSize: 20),
            ),
          ],
        ),
      ],
    );
  }
}
