import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/chores/data/chore_repository.dart';
import 'package:dailythach/features/chores/domain/chore.dart';
import 'package:dailythach/features/chores/domain/repetition.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Jour de décembre 2026. Les tests se passent le mercredi 16.
Day dec(int day) => Day(2026, 12, day);

Chore chore({
  String? id,
  String title = 'Passer l’aspirateur',
  Day? start,
  int every = 1,
  RepetitionUnit unit = RepetitionUnit.days,
  String description = '',
  Set<Day> done = const {},
}) => Chore(
  id: id ?? title,
  title: title,
  start: start ?? dec(1),
  repetition: Repetition(every, unit),
  description: description,
  completedDays: done,
);

/// Les tâches de la maquette : une en retard, une à faire, une faite, une à
/// venir.
List<Chore> sampleChores() => [
  chore(
    title: 'Nettoyer la salle de bain',
    start: dec(7),
    unit: RepetitionUnit.weeks,
    done: {dec(7)},
  ),
  chore(title: 'Passer la serpillière', start: dec(2), every: 2),
  chore(title: 'Faire la vaisselle', done: {dec(15), dec(16)}),
  chore(title: 'Passer l’aspirateur', every: 2, done: {dec(15)}),
];

/// Remplit la base pour `pumpApp(seed: ...)`.
Future<void> Function(ProviderContainer) seedChores(List<Chore> chores) =>
    (container) async {
      for (final item in chores) {
        await container.read(choreRepositoryProvider).save(item);
      }
    };
