import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/sport/data/sport_repository.dart';
import 'package:dailythach/features/sport/data/weight_repository.dart';
import 'package:dailythach/features/sport/domain/done_exercise.dart';
import 'package:dailythach/features/sport/domain/exercise.dart';
import 'package:dailythach/features/sport/domain/exercise_type.dart';
import 'package:dailythach/features/sport/domain/muscle.dart';
import 'package:dailythach/features/sport/domain/step_count.dart';
import 'package:dailythach/features/sport/domain/weight_entry.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Jour des tests : mercredi 16 décembre 2026.
final wednesday = Day(2026, 12, 16);

/// Écran assez haut pour afficher toute la page Sport sans défiler.
const tallScreen = Size(390, 1600);

var _count = 0;

DoneExercise done({
  String? id,
  String name = 'Développé couché',
  ExerciseType type = ExerciseType.strength,
  int minutes = 15,
  Day? day,
  int? sets,
  int? reps,
  int? loadGrams,
  Set<Muscle> primary = const {},
  Set<Muscle> secondary = const {},
}) => DoneExercise(
  id: id ?? 'e${(_count++).toString().padLeft(4, '0')}',
  day: day ?? wednesday,
  exercise: Exercise(
    id: name,
    name: name,
    type: type,
    primary: primary,
    secondary: secondary,
  ),
  minutes: minutes,
  sets: sets,
  reps: reps,
  loadGrams: loadGrams,
);

/// La journée de la maquette : 5 240 pas, 25 min de renforcement, 20 min de
/// cardio.
List<DoneExercise> sampleExercises() => [
  done(),
  done(name: 'Squat', minutes: 10),
  done(name: 'Vélo', type: ExerciseType.cardio, minutes: 20),
];

/// Remplit la base pour `pumpApp(seed: ...)`.
Future<void> Function(ProviderContainer) seedSport({
  int? steps,
  List<DoneExercise> exercises = const [],
}) => (container) async {
  if (steps != null) {
    await container
        .read(stepsRepositoryProvider)
        .save(StepCount(day: wednesday, steps: steps));
  }
  for (final exercise in exercises) {
    await container.read(doneExercisesRepositoryProvider).save(exercise);
  }
};

/// Relevés de poids en grammes, par jour.
Future<void> Function(ProviderContainer) seedWeights(Map<Day, int> weights) =>
    (container) async {
      for (final MapEntry(key: day, value: grams) in weights.entries) {
        await container
            .read(weightRepositoryProvider)
            .save(WeightEntry(day: day, grams: grams));
      }
    };

/// Trouve un texte, quelles que soient les espaces insécables des nombres.
Finder findNumber(String text) => find.byWidgetPredicate(
  (widget) =>
      widget is Text &&
      (widget.data ?? widget.textSpan?.toPlainText())?.replaceAll(
            RegExp('[\u00A0\u202F]'),
            ' ',
          ) ==
          text,
  description: 'nombre « $text »',
);
