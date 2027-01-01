import 'dart:ui';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'buttons.dart';

/// Ouvre une petite fenêtre par le bas, avec la page floutée derrière.
Future<T?> showAppSheet<T>(BuildContext context, WidgetBuilder builder) {
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Fermer',
    barrierColor: Colors.transparent,
    transitionDuration: reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 380),
    pageBuilder: (context, _, _) =>
        Align(alignment: Alignment.bottomCenter, child: builder(context)),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: curved,
                builder: (context, _) => BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: 14 * curved.value,
                    sigmaY: 14 * curved.value,
                  ),
                  child: ColoredBox(
                    color: Color.lerp(
                      Colors.transparent,
                      context.colors.veil,
                      curved.value,
                    )!,
                  ),
                ),
              ),
            ),
          ),
          SlideTransition(
            position: Tween(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        ],
      );
    },
  );
}

/// Contenu d'une petite fenêtre : poignée, titre, champs et boutons.
///
/// Le contenu défile quand il est trop haut, et [actions] restent toujours
/// visibles au-dessus du clavier.
class AppSheet extends StatelessWidget {
  const AppSheet({
    required this.title,
    required this.children,
    this.actions = const [],
    super.key,
  });

  final String title;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    const radius = BorderRadius.vertical(top: Radius.circular(30));
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 560,
          maxHeight: media.size.height - media.padding.top - 12 - keyboard,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: Material(
              color: colors.sheet,
              shape: RoundedRectangleBorder(
                borderRadius: radius,
                side: BorderSide(color: colors.edge),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SheetHeader(title: title),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: children,
                      ),
                    ),
                  ),
                  if (actions.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        0,
                        20,
                        keyboard > 0 ? 12 : media.padding.bottom + 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 10,
                        children: actions,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Glisser cette zone vers le bas ferme la fenêtre.
class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onVerticalDragEnd: (details) {
      if ((details.primaryVelocity ?? 0) > 250) {
        Navigator.of(context).maybePop();
      }
    },
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: context.colors.muted.withValues(alpha: .4),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: AppText.sheetTitle),
                ),
              ),
              CircleButton(
                icon: LucideIcons.x,
                label: 'Fermer',
                size: 44,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Demande une confirmation. Renvoie `true` seulement si elle est donnée.
Future<bool> confirmDeletion(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Supprimer',
}) async {
  final confirmed = await showAppSheet<bool>(
    context,
    (context) => AppSheet(
      title: title,
      actions: [
        PillButton(
          label: confirmLabel,
          icon: LucideIcons.trash2,
          tone: ButtonTone.dangerFilled,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        PillButton(
          label: 'Annuler',
          tone: ButtonTone.soft,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
      children: [Text(message, style: AppText.body)],
    ),
  );
  return confirmed ?? false;
}
