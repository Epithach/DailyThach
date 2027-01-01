import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/list_row.dart';
import '../../domain/done_exercise.dart';
import '../sport_texts.dart';

/// Un exo fait, avec sa durée.
class ExerciseRow extends StatelessWidget {
  const ExerciseRow(this.exercise, {super.key});

  final DoneExercise exercise;

  @override
  Widget build(BuildContext context) => ListRow(
    leading: Icon(exercise.type.icon, size: 22),
    title: exercise.name,
    subtitle: exercise.effortLabel,
    trailing: Text(
      '${exercise.minutes} min',
      style: AppText.body.copyWith(fontWeight: FontWeight.w500),
    ),
  );
}
