import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:secondary_sales/core/offline/database/tables/cache_entries_table.dart';
import 'package:secondary_sales/core/offline/database/tables/id_mappings_table.dart';
import 'package:secondary_sales/core/offline/database/tables/sync_tasks_table.dart';

export 'package:secondary_sales/core/offline/database/tables/sync_tasks_table.dart' show SyncTaskStatus;

part 'app_database.g.dart';

/// The phone's own database (SQLite, through Drift): the outbox of changes waiting to sync, the
/// saved answers for offline reads, and the local → server id map.
///
/// After changing a table run:
///
/// ```bash
/// dart run build_runner build --delete-conflicting-outputs
/// ```
///
/// and when the change touches a table that already shipped, raise [schemaVersion] and add a step
/// to [migration] — a phone with the old version keeps its data and is upgraded in place.
@DriftDatabase(tables: [SyncTasks, CacheEntries, IdMappings])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_open());

  /// For tests: e.g. `AppDatabase.forTesting(NativeDatabase.memory())`.
  AppDatabase.forTesting(super.executor);

  /// The file is `app_data.sqlite` in the app's documents folder. The name stays fixed across a
  /// project rename, so an update never loses what was saved.
  static QueryExecutor _open() => driftDatabase(name: 'app_data');

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // One step per version, oldest first, e.g.:
      // if (from < 2) await m.addColumn(syncTasks, syncTasks.label);
      // if (from < 3) await m.createTable(orders);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Empties every table — on log out, or when another account signs in on this phone.
  Future<void> clearAll() => transaction(() async {
    for (final table in allTables) {
      await delete(table).go();
    }
  });
}
