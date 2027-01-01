import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/buttons.dart';

abstract final class HomeBlock {
  /// Espace entre les blocs, réduit sur un petit écran pour que les trois
  /// restent visibles ensemble.
  static double spacing(BuildContext context) => isCompact(context) ? 12 : 26;

  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).height < 740;
}

/// Rend tout un bloc cliquable, pour ouvrir la page de son domaine.
class HomeBlockLink extends StatelessWidget {
  const HomeBlockLink({
    required this.path,
    required this.label,
    required this.child,
    super.key,
  });

  final String path;

  /// Lu par VoiceOver, par exemple « Ouvrir les dépenses ».
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    onTapHint: label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.go(path),
      child: child,
    ),
  );
}

/// Bloc d'un domaine sans donnée : il propose de commencer la saisie.
class EmptyHomeBlock extends StatelessWidget {
  const EmptyHomeBlock({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onStart,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: AppText.heading)),
        ],
      ),
      const SizedBox(height: 4),
      Text(message, style: AppText.small.copyWith(color: context.colors.muted)),
      SizedBox(height: HomeBlock.isCompact(context) ? 8 : 14),
      PillButton(
        label: actionLabel,
        icon: LucideIcons.plus,
        tone: ButtonTone.soft,
        onPressed: onStart,
      ),
    ],
  );
}
