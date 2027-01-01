import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/text.dart';
import '../../../core/time/day.dart';
import '../../../core/time/today.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/load_error.dart';
import '../data/sport_repository.dart';
import '../domain/exercise_type.dart';
import '../domain/sport_day.dart';
import 'widgets/big_value.dart';
import 'widgets/type_row.dart';

/// Journée de sport : pas, renforcement, mobilité et cardio.
class SportPage extends ConsumerWidget {
  const SportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    return AppPage(
      title: 'Sport',
      subtitle: today.longLabel.capitalized,
      children: switch (ref.watch(sportDayProvider(today))) {
        AsyncError() => const [LoadError()],
        AsyncValue(:final value?) => _content(value),
        _ => const [],
      },
    );
  }

  List<Widget> _content(SportDay day) => [
    const SizedBox(height: 20),
    BigValue(
      value: formatInt(day.steps),
      details: 'pas sur ${formatInt(day.goals.steps)}',
    ),
    const SizedBox(height: 12),
    for (final type in ExerciseType.values) TypeRow(type: type, day: day),
  ];
}
