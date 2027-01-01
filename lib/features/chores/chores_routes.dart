import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'presentation/chore_page.dart';
import 'presentation/chores_page.dart';

abstract final class ChoresPaths {
  static const home = '/menage';

  static String chore(String id) => '$home/tache/$id';
}

List<RouteBase> choresRoutes(GlobalKey<NavigatorState> rootKey) => [
  GoRoute(
    path: ChoresPaths.home,
    builder: (context, state) => const ChoresPage(),
    routes: [
      GoRoute(
        path: 'tache/:id',
        // La fiche couvre la barre de navigation.
        parentNavigatorKey: rootKey,
        builder: (context, state) => ChorePage(id: state.pathParameters['id']!),
      ),
    ],
  ),
];
