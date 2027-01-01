import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'presentation/settings_page.dart';

abstract final class SettingsPaths {
  static const home = '/parametres';
}

List<RouteBase> settingsRoutes(GlobalKey<NavigatorState> rootKey) => [
  GoRoute(
    path: 'parametres',
    parentNavigatorKey: rootKey,
    builder: (context, state) => const SettingsPage(),
  ),
];
