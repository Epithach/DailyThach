import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'domain/exercise_type.dart';
import 'presentation/create_exercise_page.dart';
import 'presentation/day_exercises_page.dart';
import 'presentation/goals_page.dart';
import 'presentation/muscles_page.dart';
import 'presentation/pick_exercise_page.dart';
import 'presentation/sport_page.dart';
import 'presentation/weight_page.dart';

abstract final class SportPaths {
  static const home = '/sport';

  static const goals = '$home/objectifs';
  static const muscles = '$home/muscles';
  static const weight = '$home/poids';

  static String add([ExerciseType type = ExerciseType.strength]) =>
      '$home/ajouter?type=${type.name}';

  static String create(ExerciseType type) =>
      '$home/creer-un-exo?type=${type.name}';

  static String exercises(ExerciseType type) => '$home/exos/${type.name}';
}

/// Type demandé dans l'adresse, le renforcement par défaut.
ExerciseType _typeOf(GoRouterState state) =>
    ExerciseType.values.asNameMap()[state.uri.queryParameters['type']] ??
    ExerciseType.strength;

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
      GoRoute(path: 'poids', builder: (context, state) => const WeightPage()),
      GoRoute(
        path: 'muscles',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const MusclesPage(),
      ),
      GoRoute(
        path: 'ajouter',
        parentNavigatorKey: rootKey,
        builder: (context, state) =>
            PickExercisePage(initialType: _typeOf(state)),
      ),
      GoRoute(
        path: 'creer-un-exo',
        parentNavigatorKey: rootKey,
        builder: (context, state) =>
            CreateExercisePage(initialType: _typeOf(state)),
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
