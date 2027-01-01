import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/text.dart';
import '../domain/done_exercise.dart';
import '../domain/exercise_type.dart';
import '../domain/kilos.dart';
import '../domain/sport_day.dart';

extension ExerciseTypeIcon on ExerciseType {
  IconData get icon => switch (this) {
    ExerciseType.strength => LucideIcons.dumbbell,
    ExerciseType.mobility => LucideIcons.personStanding,
    ExerciseType.cardio => LucideIcons.heartPulse,
  };
}

/// « 72,4 kg », toujours avec une décimale.
String formatWeight(int grams) =>
    '${grams ~/ 1000},${grams % 1000 ~/ 100}\u00A0kg';

/// « −1,2 kg », « +0,4 kg », ou « 0,0 kg ».
String formatWeightChange(int grams) => switch (grams) {
  < 0 => '−${formatWeight(-grams)}',
  0 => formatWeight(0),
  _ => '+${formatWeight(grams)}',
};

extension DoneExerciseTexts on DoneExercise {
  /// « 4 × 10 à 40 kg ». Vide si rien n'a été précisé.
  String get effortLabel {
    final effort = switch ((sets, reps)) {
      (final sets?, final reps?) => '$sets × $reps',
      (final sets?, null) => countLabel(sets, 'série'),
      (null, final reps?) => countLabel(reps, 'répétition'),
      _ => null,
    };
    final load = loadGrams == null ? null : '${gramsToInput(loadGrams!)} kg';
    return [?effort, ?load].join(' à ');
  }
}

extension SportDayTexts on SportDay {
  /// « 25 / 30 min », ou « Rien à faire » quand la durée est réglée sur 0.
  String minutesLabel(ExerciseType type) {
    final done = minutesDone(type);
    final goal = goals.minutesFor(type);
    if (goal > 0) return '$done / $goal min';
    return done == 0 ? 'Rien à faire' : '$done min';
  }
}
