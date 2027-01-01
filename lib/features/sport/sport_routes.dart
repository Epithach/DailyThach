import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'presentation/sport_page.dart';

abstract final class SportPaths {
  static const home = '/sport';
}

List<RouteBase> sportRoutes(GlobalKey<NavigatorState> rootKey) => [
  GoRoute(
    path: SportPaths.home,
    builder: (context, state) => const SportPage(),
  ),
];
