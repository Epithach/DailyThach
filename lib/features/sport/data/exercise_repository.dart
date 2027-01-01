import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/collection.dart';
import '../../../core/storage/database.dart';
import '../domain/exercise.dart';
import '../domain/exercise_catalog.dart';

/// Exos créés par l'utilisateur.
final customExercisesRepositoryProvider = Provider(
  (ref) => Collection<Exercise>(
    ref.watch(databaseProvider),
    'custom_exercises',
    idOf: (exercise) => exercise.id,
    toJson: (exercise) => exercise.toJson(),
    fromJson: Exercise.fromJson,
  ),
);

final _customExercisesProvider = StreamProvider<List<Exercise>>(
  (ref) => ref.watch(customExercisesRepositoryProvider).watchAll(),
);

/// Exos de l'app et exos créés.
final exercisesProvider = Provider<List<Exercise>>(
  (ref) => [...exerciseCatalog, ...?ref.watch(_customExercisesProvider).value],
);
