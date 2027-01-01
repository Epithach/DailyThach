import 'package:sembast/sembast.dart';

typedef Json = Map<String, Object?>;

/// Un ensemble d'objets du même type, rangés en JSON dans la base locale.
///
/// Les dépôts de chaque domaine s'appuient dessus : ils n'ont plus qu'à dire
/// comment convertir leur objet.
class Collection<T> {
  Collection(
    this._database,
    String name, {
    required this.idOf,
    required this.toJson,
    required this.fromJson,
  }) : _store = stringMapStoreFactory.store(name);

  final Database _database;
  final StoreRef<String, Json> _store;
  final String Function(T item) idOf;
  final Json Function(T item) toJson;
  final T Function(Json json) fromJson;

  /// Émet le contenu complet, puis à nouveau après chaque changement.
  Stream<List<T>> watchAll() => _store
      .query()
      .onSnapshots(_database)
      .map((records) => [for (final r in records) fromJson(r.value)]);

  Future<List<T>> readAll() async {
    final records = await _store.find(_database);
    return [for (final r in records) fromJson(r.value)];
  }

  Future<T?> read(String id) async {
    final json = await _store.record(id).get(_database);
    return json == null ? null : fromJson(json);
  }

  Future<void> save(T item, {DatabaseClient? transaction}) =>
      _store.record(idOf(item)).put(transaction ?? _database, toJson(item));

  Future<void> delete(String id, {DatabaseClient? transaction}) =>
      _store.record(id).delete(transaction ?? _database);

  Future<void> deleteMany(
    Iterable<String> ids, {
    DatabaseClient? transaction,
  }) => _store.records(ids).delete(transaction ?? _database);
}
