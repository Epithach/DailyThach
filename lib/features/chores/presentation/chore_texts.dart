import 'package:intl/intl.dart';

import '../../../core/time/day.dart';
import '../domain/chore.dart';
import '../domain/chore_status.dart';
import '../domain/repetition.dart';

extension ChoreTexts on Chore {
  /// « Tous les 2 jours », « Tous les lundis », « Toutes les 2 semaines »…
  String get repetitionLabel {
    final Repetition(:interval, :unit) = repetition;
    return switch ((unit, interval)) {
      (RepetitionUnit.days, 1) => 'Tous les jours',
      (RepetitionUnit.weeks, 1) => 'Tous les ${start.weekdayName}s',
      (RepetitionUnit.weeks, _) => 'Toutes les $interval semaines',
      (RepetitionUnit.months, 1) => 'Tous les mois',
      (_, _) => 'Tous les $interval ${unit.label}',
    };
  }
}

extension ChoreStatusTexts on ChoreStatus {
  String get sectionTitle => switch (this) {
    ChoreStatus.overdue => 'En retard',
    ChoreStatus.dueToday => 'À faire aujourd’hui',
    ChoreStatus.doneToday => 'Faites aujourd’hui',
    ChoreStatus.upcoming => 'À venir',
  };
}

extension ChoreStateTexts on ChoreState {
  String get statusLabel => switch (status) {
    ChoreStatus.overdue => 'En retard, prévue ${dueDay!.longLabel}',
    ChoreStatus.dueToday => 'À faire aujourd’hui',
    ChoreStatus.doneToday => 'Faite aujourd’hui',
    ChoreStatus.upcoming => 'À venir',
  };
}

extension ChoreDayTexts on Day {
  /// « lundi ».
  String get weekdayName => longLabel.split(' ').first;

  /// « Demain », ou « Dim. 20 déc. ».
  String nextLabel(Day today) {
    if (differenceInDays(today) == 1) return 'Demain';
    final date = toDateTime();
    final weekday = DateFormat('E', 'fr_FR').format(date).capitalized;
    final monthName = DateFormat('MMM', 'fr_FR').format(date);
    return '$weekday ${day == 1 ? '1er' : day} $monthName'
        '${year == today.year ? '' : ' $year'}';
  }
}
