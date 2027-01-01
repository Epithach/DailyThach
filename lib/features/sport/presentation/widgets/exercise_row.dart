import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/list_row.dart';
import '../../domain/done_exercise.dart';
import '../sport_texts.dart';
import 'exercise_sheet.dart';

/// Un exo fait, avec sa durée. Un appui l'ouvre pour le modifier.
class ExerciseRow extends StatelessWidget {
  const ExerciseRow(this.exercise, {super.key});

  final DoneExercise exercise;

  @override
  Widget build(BuildContext context) => ListRow(
    leading: Icon(exercise.type.icon, size: 22),
    title: exercise.name,
    onTap: () =>
        showAppSheet<bool>(context, (context) => ExerciseSheet.edit(exercise)),
    subtitle: exercise.effortLabel,
    trailing: Text(
      '${exercise.minutes} min',
      style: AppText.body.copyWith(fontWeight: FontWeight.w500),
    ),
  );
}
