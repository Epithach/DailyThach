import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'presentation/expenses_page.dart';

abstract final class ExpensesPaths {
  static const home = '/depenses';
}

List<RouteBase> expensesRoutes(GlobalKey<NavigatorState> rootKey) => [
  GoRoute(
    path: ExpensesPaths.home,
    builder: (context, state) => const ExpensesPage(),
  ),
];
