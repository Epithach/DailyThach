import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Ligne de liste : icône, titre, détails et valeur à droite.
class ListRow extends StatelessWidget {
  const ListRow({
    required this.title,
    this.leading,
    this.subtitle,
    this.details,
    this.trailing,
    this.titleColor,
    this.onTap,
    this.onLongPress,
    super.key,
  });

  final String title;
  final Widget? leading;
  final String? subtitle;

  /// Affiché sous le sous-titre, par exemple les libellés.
  final Widget? details;
  final Widget? trailing;
  final Color? titleColor;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.line)),
        ),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 14)],
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.strong.copyWith(color: titleColor),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty)
                    Text(
                      subtitle!,
                      style: AppText.small.copyWith(color: colors.muted),
                    ),
                  ?details,
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 12), trailing!],
          ],
        ),
      ),
    );
  }
}
