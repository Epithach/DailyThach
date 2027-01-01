import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/time/day.dart';
import '../../../core/time/today.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/load_error.dart';
import '../data/movement_repository.dart';
import 'widgets/add_movement_buttons.dart';
import 'widgets/month_overview.dart';
import 'widgets/month_totals.dart';

/// Page du mois en cours.
class ExpensesPage extends ConsumerWidget {
  const ExpensesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = Month.of(ref.watch(todayProvider));
    final hasError = ref.watch(movementsProvider).hasError;
    return AppPage(
      header: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          child: Semantics(
            header: true,
            child: Text(
              month.label,
              style: AppText.sheetTitle.copyWith(fontSize: 22),
            ),
          ),
        ),
      ),
      children: hasError
          ? const [LoadError()]
          : [
              const SizedBox(height: 12),
              MonthTotals(month: month),
              const SizedBox(height: 18),
              MonthOverview(month: month),
              const SizedBox(height: 24),
              const AddMovementButtons(),
            ],
    );
  }
}
