import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/buttons.dart';
import '../../domain/label.dart';

/// Rangée de libellés qui filtre une liste. `null` : aucun filtre.
class LabelFilter extends StatelessWidget {
  const LabelFilter({
    required this.labels,
    required this.selectedId,
    required this.onChanged,
    super.key,
  });

  final List<Label> labels;
  final String? selectedId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 44,
    // La rangée défile jusqu'aux bords de l'écran.
    child: OverflowBox(
      maxWidth: MediaQuery.sizeOf(context).width,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppPage.horizontalPadding,
        ),
        children: [
          SelectChip(
            label: 'Toutes',
            selected: selectedId == null,
            onPressed: () => onChanged(null),
          ),
          for (final label in labels)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: SelectChip(
                label: label.name,
                dotColor: TagColors.at(label.colorIndex),
                selected: selectedId == label.id,
                onPressed: () => onChanged(label.id),
              ),
            ),
        ],
      ),
    ),
  );
}
