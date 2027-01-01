import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Structure commune à toutes les pages : marges, titre, retour et actions.
class AppPage extends StatelessWidget {
  const AppPage({
    this.title,
    this.subtitle,
    this.header,
    this.actions = const [],
    this.children = const [],
    this.bottomBar,
    super.key,
  }) : assert(title != null || header != null);

  final String? title;
  final String? subtitle;

  /// Remplace l'en-tête standard.
  final Widget? header;
  final List<Widget> actions;
  final List<Widget> children;

  /// Bouton fixé en bas de l'écran.
  final Widget? bottomBar;

  static const horizontalPadding = 24.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      // Au-dessus de la barre de navigation quand la page en a une.
      bottomNavigationBar: bottomBar == null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.only(bottom: 20),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: bottomBar,
              ),
            ),
      // `MediaQuery` contient ici la hauteur de la barre de navigation en verre.
      body: Builder(
        builder: (context) => ListView(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            MediaQuery.paddingOf(context).top + 12,
            horizontalPadding,
            MediaQuery.paddingOf(context).bottom + 24,
          ),
          children: [
            header ??
                PageHeader(title: title!, subtitle: subtitle, actions: actions),
            ...children,
          ],
        ),
      ),
    );
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader({
    required this.title,
    this.subtitle,
    this.actions = const [],
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final canPop = ModalRoute.canPopOf(context) ?? false;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          if (canPop)
            Transform.translate(
              offset: const Offset(-14, 0),
              child: const AppBackButton(),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: AppText.title),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: AppText.small.copyWith(color: context.colors.muted),
                  ),
              ],
            ),
          ),
          for (final action in actions) ...[const SizedBox(width: 8), action],
        ],
      ),
    );
  }
}

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Retour',
    constraints: const BoxConstraints.tightFor(width: 44, height: 44),
    padding: EdgeInsets.zero,
    onPressed: () => Navigator.of(context).maybePop(),
    icon: Icon(LucideIcons.chevronLeft, size: 24, color: context.colors.ink),
  );
}

/// Titre d'une section dans une page.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {this.color, this.trailing, super.key});

  final String text;
  final Color? color;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(text, style: AppText.heading.copyWith(color: color)),
        ),
      ),
      ?trailing,
    ],
  );
}

class AppDivider extends StatelessWidget {
  const AppDivider({this.space = 0, super.key});

  /// Espace au-dessus et en dessous du trait.
  final double space;

  @override
  Widget build(BuildContext context) =>
      Divider(height: space * 2 + 1, thickness: 1, color: context.colors.line);
}

/// Message centré quand une page n'a encore rien à montrer.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 72),
    child: Column(
      children: [
        Icon(icon, size: 48),
        const SizedBox(height: 20),
        Text(title, style: AppText.sheetTitle, textAlign: TextAlign.center),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(color: context.colors.muted),
          ),
        ),
        if (action != null) ...[const SizedBox(height: 24), action!],
      ],
    ),
  );
}
