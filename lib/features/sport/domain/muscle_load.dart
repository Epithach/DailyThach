import 'done_exercise.dart';
import 'exercise_type.dart';
import 'muscle.dart';

/// De « peu » (vert) à « beaucoup » (rouge).
enum LoadLevel {
  low('Peu'),
  moderate('Modéré'),
  high('Soutenu'),
  veryHigh('Beaucoup');

  const LoadLevel(this.label);

  final String label;

  static LoadLevel of(double score) => switch (score) {
    < 1.5 => low,
    < 2.5 => moderate,
    < 4 => high,
    _ => veryHigh,
  };
}

/// Ce qu'un muscle a reçu dans la journée.
class MuscleLoad {
  const MuscleLoad({required this.score, required this.sources});

  /// En « séries de 10 répétitions » sur un muscle principal.
  final double score;

  /// Exos qui ont sollicité ce muscle, et s'il y était principal.
  final List<({DoneExercise exercise, bool isPrimary})> sources;

  LoadLevel get level => LoadLevel.of(score);
}

/// Charge de chaque muscle sollicité. Un muscle au repos est absent.
///
/// Un muscle secondaire compte pour moitié. La mobilité étire les muscles sans
/// les fatiguer : elle ne colore pas le corps.
Map<Muscle, MuscleLoad> muscleLoads(Iterable<DoneExercise> exercises) {
  final loads = <Muscle, MuscleLoad>{};
  void add(Muscle muscle, DoneExercise exercise, {required bool isPrimary}) {
    final previous = loads[muscle];
    final score = _volume(exercise) * (isPrimary ? 1 : .5);
    loads[muscle] = MuscleLoad(
      score: (previous?.score ?? 0) + score,
      sources: [
        ...?previous?.sources,
        (exercise: exercise, isPrimary: isPrimary),
      ],
    );
  }

  for (final done in exercises) {
    if (done.type == ExerciseType.mobility) continue;
    for (final muscle in done.exercise.primary) {
      add(muscle, done, isPrimary: true);
    }
    for (final muscle in done.exercise.secondary) {
      add(muscle, done, isPrimary: false);
    }
  }
  return loads;
}

/// Volume d'un exo, en séries de 10 répétitions.
///
/// Sans séries saisies, la durée sert d'estimation : 3 minutes de renforcement
/// ou 10 minutes de cardio valent une série.
double _volume(DoneExercise done) {
  final sets =
      done.sets ?? done.minutes / (done.type == ExerciseType.strength ? 3 : 10);
  final reps = ((done.reps ?? 10) / 10).clamp(.5, 1.5);
  return sets * reps;
}
