import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/chores/chores_routes.dart';
import '../features/expenses/expenses_routes.dart';
import '../features/home/home_routes.dart';
import '../features/sport/sport_routes.dart';
import 'app_shell.dart';

/// Chaque domaine déclare ses propres routes dans `*_routes.dart`.
/// Ajouter une page ne demande donc jamais de modifier ce fichier.
final routerProvider = Provider<GoRouter>((ref) {
  final rootKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: HomePaths.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: homeRoutes(rootKey)),
          StatefulShellBranch(routes: expensesRoutes(rootKey)),
          StatefulShellBranch(routes: sportRoutes(rootKey)),
          StatefulShellBranch(routes: choresRoutes(rootKey)),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
