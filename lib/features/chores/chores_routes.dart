import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'presentation/chores_page.dart';

abstract final class ChoresPaths {
  static const home = '/menage';
}

List<RouteBase> choresRoutes(GlobalKey<NavigatorState> rootKey) => [
  GoRoute(
    path: ChoresPaths.home,
    builder: (context, state) => const ChoresPage(),
  ),
];
