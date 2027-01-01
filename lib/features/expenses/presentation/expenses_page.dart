import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/time/day.dart';
import '../../../core/time/today.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/load_error.dart';
import '../data/movement_repository.dart';
import '../domain/movement.dart';
import '../expenses_routes.dart';
import 'widgets/add_movement_buttons.dart';
import 'widgets/month_bar.dart';
import 'widgets/month_overview.dart';
import 'widgets/month_totals.dart';
import 'widgets/savings_goal_row.dart';

/// Page Dépenses : un mois par écran, que l'on fait glisser.
class ExpensesPage extends ConsumerWidget {
  const ExpensesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMonth = Month.of(ref.watch(todayProvider));
    // La clé fait repartir la page du nouveau mois quand le mois change.
    return _MonthPager(key: ValueKey(currentMonth), currentMonth: currentMonth);
  }
}

class _MonthPager extends StatefulWidget {
  const _MonthPager({required this.currentMonth, super.key});

  final Month currentMonth;

  @override
  State<_MonthPager> createState() => _MonthPagerState();
}

class _MonthPagerState extends State<_MonthPager> {
  final _controller = PageController();

  /// Page 0 : mois en cours. Page 1 : mois précédent, et ainsi de suite.
  int _monthsAgo = 0;

  int get _monthCount =>
      widget.currentMonth.differenceInMonths(oldestMonth) + 1;

  Month _monthAt(int monthsAgo) => widget.currentMonth.add(-monthsAgo);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _show(int monthsAgo) {
    final isNext = (monthsAgo - _monthsAgo).abs() == 1;
    if (isNext && !MediaQuery.disableAnimationsOf(context)) {
      _controller.animateToPage(
        monthsAgo,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      _controller.jumpToPage(monthsAgo);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: Column(
        children: [
          SizedBox(height: MediaQuery.paddingOf(context).top + 12),
          _MonthHeader(
            month: _monthAt(_monthsAgo),
            onPrevious: () => _show(_monthsAgo + 1),
            onNext: _monthsAgo == 0 ? null : () => _show(_monthsAgo - 1),
          ),
          MonthBar(
            currentMonth: widget.currentMonth,
            selectedMonthsAgo: _monthsAgo,
            onSelected: _show,
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              // Glisser vers la droite remonte dans le temps.
              reverse: true,
              itemCount: _monthCount,
              onPageChanged: (page) => setState(() => _monthsAgo = page),
              itemBuilder: (context, page) => _MonthContent(_monthAt(page)),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.month,
    required this.onPrevious,
    required this.onNext,
  });

  final Month month;
  final VoidCallback onPrevious;

  /// `null` sur le mois en cours : on ne va pas dans le futur.
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Row(
      children: [
        IconButton(
          tooltip: 'Mois précédent',
          onPressed: onPrevious,
          icon: const Icon(LucideIcons.chevronLeft),
        ),
        Expanded(
          child: Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              month.label,
              textAlign: TextAlign.center,
              style: AppText.sheetTitle.copyWith(fontSize: 22),
            ),
          ),
        ),
        if (onNext != null)
          IconButton(
            tooltip: 'Mois suivant',
            onPressed: onNext,
            icon: const Icon(LucideIcons.chevronRight),
          )
        else
          IconButton(
            tooltip: 'Catégories',
            onPressed: () => context.go(ExpensesPaths.categories),
            icon: const Icon(LucideIcons.shapes, size: 22),
          ),
      ],
    ),
  );
}

/// Contenu d'un mois. Identique pour le mois en cours et les mois passés.
class _MonthContent extends ConsumerWidget {
  const _MonthContent(this.month);

  final Month month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasError = ref.watch(movementsProvider).hasError;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppPage.horizontalPadding,
        12,
        AppPage.horizontalPadding,
        MediaQuery.paddingOf(context).bottom + 24,
      ),
      children: hasError
          ? const [LoadError()]
          : [
              MonthTotals(month: month),
              const SizedBox(height: 18),
              MonthOverview(month: month),
              const SizedBox(height: 12),
              SavingsGoalRow(month: month),
              const SizedBox(height: 24),
              AddMovementButtons(month: month),
            ],
    );
  }
}
