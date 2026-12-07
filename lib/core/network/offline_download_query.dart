import 'package:secondary_sales/core/utils/date_time_helper.dart';

/// The query every offline download of the data sync carries.
abstract final class OfflineDownloadQuery {
  /// `last_update_after`: [lastSync] in ISO 8601 UTC (`2026-11-22T07:39:01Z`), as the manifest's
  /// `server_time` it comes from, or null the first time.
  ///
  /// The key is sent either way. A query string has no null, so Dio sends a null one as the bare
  /// key, `?last_update_after`, which is not the text "null".
  static Map<String, dynamic> lastUpdateAfter(DateTime? lastSync) => {
    'last_update_after': lastSync == null ? null : DateTimeHelper.toUtcIsoSeconds(date: lastSync),
  };
}
