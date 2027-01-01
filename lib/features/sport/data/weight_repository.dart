import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/collection.dart';
import '../../../core/storage/database.dart';
import '../domain/weight_entry.dart';

/// Un relevé par jour : une nouvelle saisie remplace la précédente.
final weightRepositoryProvider = Provider(
  (ref) => Collection<WeightEntry>(
    ref.watch(databaseProvider),
    'weights',
    idOf: (entry) => entry.day.toIso(),
    toJson: (entry) => entry.toJson(),
    fromJson: WeightEntry.fromJson,
  ),
);

/// Tous les relevés, du plus récent au plus ancien.
final weightsProvider = StreamProvider<List<WeightEntry>>(
  (ref) => ref
      .watch(weightRepositoryProvider)
      .watchAll()
      .map((entries) => entries..sort((a, b) => b.day.compareTo(a.day))),
);
