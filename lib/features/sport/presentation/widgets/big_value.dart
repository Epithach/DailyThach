import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

/// Grande valeur suivie d'une précision : « 5 240 pas sur 8 000 ».
class BigValue extends StatelessWidget {
  const BigValue({required this.value, required this.details, super.key});

  final String value;
  final String details;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(value, style: AppText.display),
          const SizedBox(width: 9),
          Text(
            details,
            style: AppText.body.copyWith(color: context.colors.muted),
          ),
        ],
      ),
    ),
  );
}
