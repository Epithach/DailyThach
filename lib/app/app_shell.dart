import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/glass_nav_bar.dart';

/// Cadre commun aux quatre onglets, avec la barre de navigation en verre.
class AppShell extends StatefulWidget {
  const AppShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  static const destinations = [
    NavDestination(icon: LucideIcons.house, label: 'Accueil'),
    NavDestination(icon: LucideIcons.wallet, label: 'Dépenses'),
    NavDestination(icon: LucideIcons.dumbbell, label: 'Sport'),
    NavDestination(icon: LucideIcons.sparkles, label: 'Ménage'),
  ];

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _transition = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
    value: 1,
  );

  @override
  void didUpdateWidget(AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    final changed = oldWidget.shell.currentIndex != widget.shell.currentIndex;
    if (changed && !MediaQuery.disableAnimationsOf(context)) {
      _transition.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _transition.dispose();
    super.dispose();
  }

  void _select(int index) {
    // Un second appui sur l'onglet actif ramène à sa première page.
    widget.shell.goBranch(
      index,
      initialLocation: index == widget.shell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(
      parent: _transition,
      curve: Curves.easeOutCubic,
    );
    final onHome = widget.shell.currentIndex == 0;
    return PopScope(
      // Le retour du système ramène d'abord à l'accueil.
      canPop: onHome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(0);
      },
      child: Scaffold(
        extendBody: true,
        body: FadeTransition(
          opacity: curve,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, .015),
              end: Offset.zero,
            ).animate(curve),
            child: widget.shell,
          ),
        ),
        bottomNavigationBar: GlassNavBar(
          destinations: AppShell.destinations,
          currentIndex: widget.shell.currentIndex,
          onSelected: _select,
        ),
      ),
    );
  }
}
