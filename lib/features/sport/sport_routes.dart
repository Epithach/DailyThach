import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'domain/exercise_type.dart';
import 'presentation/day_exercises_page.dart';
import 'presentation/goals_page.dart';
import 'presentation/pick_exercise_page.dart';
import 'presentation/sport_page.dart';

abstract final class SportPaths {
  static const home = '/sport';

  static const goals = '$home/objectifs';

  static String add([ExerciseType type = ExerciseType.strength]) =>
      '$home/ajouter?type=${type.name}';

  static String exercises(ExerciseType type) => '$home/exos/${type.name}';
}

List<RouteBase> sportRoutes(GlobalKey<NavigatorState> rootKey) => [
  GoRoute(
    path: SportPaths.home,
    builder: (context, state) => const SportPage(),
    routes: [
      GoRoute(
        path: 'objectifs',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const GoalsPage(),
      ),
      GoRoute(
        path: 'ajouter',
        parentNavigatorKey: rootKey,
        builder: (context, state) => PickExercisePage(
          initialType:
              ExerciseType.values
                  .asNameMap()[state.uri.queryParameters['type']] ??
              ExerciseType.strength,
        ),
      ),
      GoRoute(
        path: 'exos/:type(strength|mobility|cardio)',
        builder: (context, state) => DayExercisesPage(
          type: ExerciseType.values.byName(state.pathParameters['type']!),
        ),
      ),
    ],
  ),
];
