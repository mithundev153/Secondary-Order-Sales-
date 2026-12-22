import 'package:drift/drift.dart';

/// The last answer the server gave for a read, kept as JSON under a key such as `orders|page=1`.
/// It is what a list or detail shows while the phone is offline.
///
/// One generic table serves every feature, so a new feature works offline without a migration.
/// A feature that must search or filter large data offline gets its own table instead (see
/// OFFLINE.md).
@DataClassName('CacheEntry')
class CacheEntries extends Table {
  TextColumn get cacheKey => text()();

  /// The JSON, as text.
  TextColumn get payload => text()();

  DateTimeColumn get savedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {cacheKey};
}
