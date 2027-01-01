import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/exercise_type.dart';
import '../domain/sport_day.dart';

extension ExerciseTypeIcon on ExerciseType {
  IconData get icon => switch (this) {
    ExerciseType.strength => LucideIcons.dumbbell,
    ExerciseType.mobility => LucideIcons.personStanding,
    ExerciseType.cardio => LucideIcons.heartPulse,
  };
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
