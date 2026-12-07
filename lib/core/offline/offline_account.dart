import 'package:secondary_sales/core/local/local_storage.dart';
import 'package:secondary_sales/core/offline/database/app_database.dart';
import 'package:secondary_sales/core/offline/sync/sync_engine.dart';

/// Keeps the phone's offline data with the account it belongs to.
///
/// - **Log out**: everything is deleted ([clear]) — the next person on this phone sees nothing of it.
/// - **Session expired**: nothing is deleted. Changes made offline wait, and go out once the same
///   person signs in again.
/// - **Sign in**: when it is a different account from the one the data belongs to, the data is
///   deleted first ([claim]); otherwise syncing picks up where it stopped.
class OfflineAccount {
  OfflineAccount({required AppDatabase database, required SyncEngine engine, required LocalStorage localStorage})
    : _db = database,
      _engine = engine,
      _localStorage = localStorage;

  final AppDatabase _db;
  final SyncEngine _engine;
  final LocalStorage _localStorage;

  static const _ownerKey = 'offlineDataOwner';

  /// Called after a successful sign-in with the account's id.
  Future<void> claim(String userId) async {
    final owner = await _localStorage.getData<String>(_ownerKey);
    if (owner != null && owner != userId) await _engine.pauseWhile(_db.clearAll);
    await _localStorage.saveData(_ownerKey, userId);
    _engine.schedule();
  }

  /// Called on log out.
  Future<void> clear() async {
    await _engine.pauseWhile(_db.clearAll);
    await _localStorage.deleteData(_ownerKey);
  }
}
