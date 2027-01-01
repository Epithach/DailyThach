import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/day.dart';
import '../../domain/movement.dart';

/// Barre horizontale pour sauter directement à un mois.
class MonthBar extends StatefulWidget {
  const MonthBar({
    required this.currentMonth,
    required this.selectedMonthsAgo,
    required this.onSelected,
    super.key,
  });

  final Month currentMonth;
  final int selectedMonthsAgo;
  final ValueChanged<int> onSelected;

  static const _itemWidth = 84.0;

  @override
  State<MonthBar> createState() => _MonthBarState();
}

class _MonthBarState extends State<MonthBar> {
  final _controller = ScrollController();

  @override
  void didUpdateWidget(MonthBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedMonthsAgo != widget.selectedMonthsAgo) _reveal();
  }

  /// Ramène le mois choisi vers le milieu de la barre.
  void _reveal() {
    if (!_controller.hasClients) return;
    final viewport = _controller.position.viewportDimension;
    final center = (widget.selectedMonthsAgo + .5) * MonthBar._itemWidth;
    _controller.animateTo(
      (center - viewport / 2).clamp(0, double.infinity),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _label(Month month) => month.year == widget.currentMonth.year
      ? month.shortName
      : '${month.shortName} ${month.year % 100}';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      height: 44,
      child: ListView.builder(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        reverse: true,
        itemCount: widget.currentMonth.differenceInMonths(oldestMonth) + 1,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemExtent: MonthBar._itemWidth,
        itemBuilder: (context, monthsAgo) {
          final selected = monthsAgo == widget.selectedMonthsAgo;
          return Semantics(
            button: true,
            selected: selected,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => widget.onSelected(monthsAgo),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? colors.fill : Colors.transparent,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Text(
                  _label(widget.currentMonth.add(-monthsAgo)),
                  maxLines: 1,
                  style: AppText.small.copyWith(
                    fontWeight: FontWeight.w600,
                    color: selected ? colors.ink : colors.muted,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
