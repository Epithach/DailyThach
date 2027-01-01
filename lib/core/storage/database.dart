import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sembast/sembast.dart';

import 'open_database_io.dart'
    if (dart.library.js_interop) 'open_database_web.dart';

/// Base ouverte au démarrage dans `main.dart`, et remplacée par une base en
/// mémoire dans les tests.
final databaseProvider = Provider<Database>(
  (ref) => throw StateError('databaseProvider doit être remplacé au démarrage'),
);

/// Ouvre la base locale : un fichier sur iPhone, IndexedDB dans le navigateur.
Future<Database> openAppDatabase() => openPlatformDatabase('dailythach.db');
