import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/collection.dart';
import '../../../core/storage/database.dart';
import '../../../core/time/day.dart';
import '../domain/done_exercise.dart';
import '../domain/sport_day.dart';
import '../domain/sport_goals.dart';
import '../domain/step_count.dart';

/// Une entrée par jour : une nouvelle saisie remplace la précédente.
final stepsRepositoryProvider = Provider(
  (ref) => Collection<StepCount>(
    ref.watch(databaseProvider),
    'steps',
    idOf: (count) => count.day.toIso(),
    toJson: (count) => count.toJson(),
    fromJson: StepCount.fromJson,
  ),
);

final doneExercisesRepositoryProvider = Provider(
  (ref) => Collection<DoneExercise>(
    ref.watch(databaseProvider),
    'done_exercises',
    idOf: (exercise) => exercise.id,
    toJson: (exercise) => exercise.toJson(),
    fromJson: DoneExercise.fromJson,
  ),
);

final _stepsProvider = StreamProvider<Map<Day, int>>(
  (ref) => ref
      .watch(stepsRepositoryProvider)
      .watchAll()
      .map((counts) => {for (final count in counts) count.day: count.steps}),
);

final _doneExercisesProvider = StreamProvider<List<DoneExercise>>(
  // L'identifiant commence par l'heure de création : il donne l'ordre d'ajout.
  (ref) => ref
      .watch(doneExercisesRepositoryProvider)
      .watchAll()
      .map((all) => all..sort((a, b) => a.id.compareTo(b.id))),
);

/// Journée de sport d'un jour. Un jour sans saisie vaut zéro partout.
final sportDayProvider = Provider.family<AsyncValue<SportDay>, Day>((ref, day) {
  final steps = ref.watch(_stepsProvider);
  final exercises = ref.watch(_doneExercisesProvider);
  return steps
      .whenData((steps) => steps[day] ?? 0)
      .combine(
        exercises,
        (steps, exercises) => SportDay(
          steps: steps,
          exercises: [
            for (final exercise in exercises)
              if (exercise.day == day) exercise,
          ],
          goals: SportGoals.defaults,
        ),
      );
});

extension _Combine<A> on AsyncValue<A> {
  /// Prêt quand les deux valeurs le sont.
  AsyncValue<C> combine<B, C>(
    AsyncValue<B> other,
    C Function(A a, B b) merge,
  ) => switch ((this, other)) {
    (AsyncValue(hasError: true, :final error?, :final stackTrace?), _) ||
    (
      _,
      AsyncValue(hasError: true, :final error?, :final stackTrace?),
    ) => AsyncError(error, stackTrace),
    (AsyncValue(hasValue: true), AsyncValue(hasValue: true)) => AsyncData(
      merge(value as A, other.value as B),
    ),
    _ => const AsyncLoading(),
  };
}
