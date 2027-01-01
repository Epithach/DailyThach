import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/time/day.dart';
import 'domain/movement.dart';
import 'presentation/categories_page.dart';
import 'presentation/expenses_page.dart';
import 'presentation/movement_list_page.dart';

abstract final class ExpensesPaths {
  static const home = '/depenses';
  static const categories = '$home/categories';

  static String list(MovementType type, Month month) =>
      '$home/detail/${type.name}/${month.toIso()}';
}

List<RouteBase> expensesRoutes(GlobalKey<NavigatorState> rootKey) => [
  GoRoute(
    path: ExpensesPaths.home,
    builder: (context, state) => const ExpensesPage(),
    routes: [
      GoRoute(
        path: 'categories',
        builder: (context, state) => const CategoriesPage(),
      ),
      GoRoute(
        path: 'detail/:type(expense|income)/:month(\\d{4}-(?:0[1-9]|1[0-2]))',
        builder: (context, state) => MovementListPage(
          type: MovementType.values.byName(state.pathParameters['type']!),
          month: Month.parse(state.pathParameters['month']!),
        ),
      ),
    ],
  ),
];
