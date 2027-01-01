import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../settings/settings_routes.dart';
import 'presentation/home_page.dart';

abstract final class HomePaths {
  static const home = '/';
}

List<RouteBase> homeRoutes(GlobalKey<NavigatorState> rootKey) => [
  GoRoute(
    path: HomePaths.home,
    builder: (context, state) => const HomePage(),
    routes: settingsRoutes(rootKey),
  ),
];
