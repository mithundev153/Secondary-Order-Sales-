import 'package:drift/drift.dart';

/// Where a queued change stands. A change that reached the server is deleted, so there is no
/// "done" state.
enum SyncTaskStatus {
  /// Waiting its turn (or its next retry, see [SyncTasks.nextAttemptAt]).
  pending,

  /// Being sent right now.
  running,

  /// The server turned it down (e.g. 422) or it ran out of retries. It stays here until the user
  /// retries or discards it from the Sync page; it never blocks the changes behind it.
  failed,
}

/// The outbox: every create / update / delete made on the phone, in the order it was made, until
/// the server has it. The sync engine sends them oldest first.
@DataClassName('SyncTask')
class SyncTasks extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// A uuid for this one change. Sent as the `Idempotency-Key` header, so a request that reached
  /// the server but whose answer was lost is not applied twice when it is sent again.
  TextColumn get operationId => text()();

  /// What it is about, e.g. `order` — for grouping and the Sync page.
  TextColumn get entity => text()();

  /// The uuid the phone gave the record (see `LocalId`), when the change is about one record.
  TextColumn get localId => text().nullable()();

  /// `POST`, `PUT`, `PATCH` or `DELETE`.
  TextColumn get method => text()();

  /// Path under the API base URL. May hold `{{local:<uuid>}}` for a record created offline; it is
  /// swapped for the server's id before sending.
  TextColumn get endpoint => text()();

  /// The JSON body, as text. Same placeholders as [endpoint].
  TextColumn get body => text().nullable()();

  /// What the user sees on the Sync page, e.g. "Order for Rahim Store".
  TextColumn get label => text().nullable()();

  TextColumn get status => textEnum<SyncTaskStatus>().withDefault(Constant(SyncTaskStatus.pending.name))();

  IntColumn get attempts => integer().withDefault(const Constant(0))();

  /// Why the last try failed: the server's message, or a token `ErrorText` translates.
  TextColumn get lastError => text().nullable()();

  /// Not before this time (back-off after a failed try). Null: as soon as possible.
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {operationId},
  ];
}
