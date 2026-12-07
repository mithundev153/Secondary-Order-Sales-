import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:secondary_sales/core/offline/database/app_database.dart';

/// An answer and when it was saved — [fromCache] when it came off the phone rather than the server
/// just now (e.g. "Offline · showing data saved at 9:14 AM").
class Cached<T> {
  final T data;
  final DateTime savedAt;
  final bool fromCache;

  const Cached(this.data, this.savedAt, {this.fromCache = true});

  /// Straight from the server.
  Cached.fresh(this.data) : savedAt = DateTime.now(), fromCache = false;

  Duration get age => DateTime.now().difference(savedAt);

  bool isOlderThan(Duration maxAge) => age > maxAge;
}

/// Saved server answers, as JSON under a key. Used through `OfflineFirst`; reach for it directly
/// only for something `OfflineFirst` does not cover.
class CacheStore {
  CacheStore(this._db);

  final AppDatabase _db;

  $CacheEntriesTable get _entries => _db.cacheEntries;

  Future<Cached<Object?>?> read(String key) async {
    final row = await (_db.select(_entries)..where((t) => t.cacheKey.equals(key))).getSingleOrNull();
    return row == null ? null : Cached(jsonDecode(row.payload), row.savedAt);
  }

  Stream<Cached<Object?>?> watch(String key) => (_db.select(_entries)..where((t) => t.cacheKey.equals(key)))
      .watchSingleOrNull()
      .map((row) => row == null ? null : Cached(jsonDecode(row.payload), row.savedAt));

  Future<void> write(String key, Object? json) => _db
      .into(_entries)
      .insertOnConflictUpdate(
        CacheEntriesCompanion.insert(cacheKey: key, payload: jsonEncode(json), savedAt: DateTime.now()),
      );

  Future<void> remove(String key) => (_db.delete(_entries)..where((t) => t.cacheKey.equals(key))).go();

  /// Removes every key that starts with [prefix] — e.g. all pages of a list.
  /// (A key range, not LIKE, so `_` and `%` in a key mean themselves.)
  Future<void> removePrefix(String prefix) =>
      (_db.delete(_entries)..where(
            (t) => t.cacheKey.isBiggerOrEqualValue(prefix) & t.cacheKey.isSmallerThanValue('$prefix\u{10FFFF}'),
          ))
          .go();
}
