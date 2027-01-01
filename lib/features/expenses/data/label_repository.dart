import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/collection.dart';
import '../../../core/storage/database.dart';
import '../domain/label.dart';

final labelRepositoryProvider = Provider(
  (ref) => Collection<Label>(
    ref.watch(databaseProvider),
    'labels',
    idOf: (label) => label.id,
    toJson: (label) => label.toJson(),
    fromJson: Label.fromJson,
  ),
);

/// Tous les libellés, par ordre alphabétique.
final labelsProvider = StreamProvider<List<Label>>(
  (ref) => ref
      .watch(labelRepositoryProvider)
      .watchAll()
      .map(
        (labels) => labels
          ..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          ),
      ),
);
