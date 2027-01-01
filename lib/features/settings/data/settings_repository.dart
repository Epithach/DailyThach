import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sembast/sembast.dart';

import '../../../core/storage/database.dart';
import '../domain/app_settings.dart';

final settingsRepositoryProvider = Provider(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

class SettingsRepository {
  const SettingsRepository(this._database);

  final Database _database;

  static final _record = stringMapStoreFactory
      .store('settings')
      .record('appearance');

  Future<AppSettings> read() async {
    final json = await _record.get(_database);
    return json == null ? const AppSettings() : AppSettings.fromJson(json);
  }

  Future<void> save(AppSettings settings) =>
      _record.put(_database, settings.toJson());
}

/// Réglages lus dans `main.dart` avant le premier affichage. Sans cela, l'app
/// s'ouvrirait un instant en clair avant de passer en sombre.
final initialSettingsProvider = Provider((ref) => const AppSettings());

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(initialSettingsProvider);

  /// Applique tout de suite, puis enregistre.
  Future<void> change(AppSettings settings) {
    state = settings;
    return ref.read(settingsRepositoryProvider).save(settings);
  }

  Future<void> reset() => change(const AppSettings());
}
