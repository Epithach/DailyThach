import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/collection.dart';
import '../../../core/storage/database.dart';
import '../../../core/time/today.dart';
import '../domain/chore.dart';
import '../domain/chores_overview.dart';

final choreRepositoryProvider = Provider(
  (ref) => Collection<Chore>(
    ref.watch(databaseProvider),
    'chores',
    idOf: (chore) => chore.id,
    toJson: (chore) => chore.toJson(),
    fromJson: Chore.fromJson,
  ),
);

final choresProvider = StreamProvider<List<Chore>>(
  (ref) => ref.watch(choreRepositoryProvider).watchAll(),
);

/// Recalculé à chaque changement d'une tâche et à chaque nouveau jour.
final choresOverviewProvider = Provider<AsyncValue<ChoresOverview>>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(choresProvider)
      .whenData((chores) => ChoresOverview.of(chores, today));
});
