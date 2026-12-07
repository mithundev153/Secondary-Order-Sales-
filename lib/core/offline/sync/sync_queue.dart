import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:secondary_sales/core/offline/database/app_database.dart';
import 'package:secondary_sales/core/offline/sync/local_id.dart';

/// A change to send to the server, as the feature describes it.
class SyncRequest {
  /// What it is about, e.g. `order`.
  final String entity;

  /// `POST`, `PUT`, `PATCH` or `DELETE`.
  final String method;

  /// Path under the API base URL, e.g. `ApiEndpoints.orders`.
  final String endpoint;

  /// JSON-encodable body.
  final Object? body;

  /// The record's local id (see [LocalId]); for a create, the server's id is mapped onto it.
  final String? localId;

  /// What the user sees on the Sync page.
  final String? label;

  const SyncRequest({
    required this.entity,
    required this.method,
    required this.endpoint,
    this.body,
    this.localId,
    this.label,
  });

  const SyncRequest.create({required this.entity, required this.endpoint, required this.body, this.localId, this.label})
    : method = 'POST';

  const SyncRequest.update({
    required this.entity,
    required this.endpoint,
    required this.body,
    this.localId,
    this.label,
    this.method = 'PUT',
  });

  const SyncRequest.delete({required this.entity, required this.endpoint, this.localId, this.label})
    : method = 'DELETE',
      body = null;
}

/// The outbox in the phone's database. Features add to it through `OfflineFirst.enqueue`; the
/// sync engine takes from it; the Sync page lists, retries and discards.
class SyncQueue {
  SyncQueue(this._db);

  final AppDatabase _db;

  $SyncTasksTable get _tasks => _db.syncTasks;

  /// Adds [request] at the end. Returns the change's operation id.
  Future<String> add(SyncRequest request) async {
    final operationId = LocalId.create();
    await _db
        .into(_tasks)
        .insert(
          SyncTasksCompanion.insert(
            operationId: operationId,
            entity: request.entity,
            method: request.method.toUpperCase(),
            endpoint: request.endpoint,
            localId: Value(request.localId),
            body: Value(request.body == null ? null : jsonEncode(request.body)),
            label: Value(request.label),
          ),
        );
    return operationId;
  }

  /// The oldest change still to send (failed ones are set aside), or null when there is none.
  Future<SyncTask?> head() =>
      (_db.select(_tasks)
            ..where((t) => t.status.equalsValue(SyncTaskStatus.pending))
            ..orderBy([(t) => OrderingTerm.asc(t.id)])
            ..limit(1))
          .getSingleOrNull();

  Future<void> markRunning(SyncTask task) => _write(task.id, SyncTasksCompanion(status: const Value(SyncTaskStatus.running)));

  /// The server has it: the change leaves the queue, and a create's server id is remembered.
  Future<void> complete(SyncTask task, {String? serverId}) => _db.transaction(() async {
    await (_db.delete(_tasks)..where((t) => t.id.equals(task.id))).go();
    final localId = task.localId;
    if (serverId != null && serverId.isNotEmpty && localId != null && task.method == 'POST') {
      await _db
          .into(_db.idMappings)
          .insertOnConflictUpdate(IdMappingsCompanion.insert(localId: localId, entity: task.entity, serverId: serverId));
    }
  });

  /// Try again at [at] (a network or server hiccup).
  Future<void> retryAt(SyncTask task, DateTime at, {required String error, bool countAttempt = true}) => _write(
    task.id,
    SyncTasksCompanion(
      status: const Value(SyncTaskStatus.pending),
      attempts: Value(task.attempts + (countAttempt ? 1 : 0)),
      lastError: Value(error),
      nextAttemptAt: Value(at),
    ),
  );

  /// Set aside until the user decides (the server turned it down).
  Future<void> fail(SyncTask task, {required String error}) => _write(
    task.id,
    SyncTasksCompanion(
      status: const Value(SyncTaskStatus.failed),
      attempts: Value(task.attempts + 1),
      lastError: Value(error),
    ),
  );

  /// Back in line, to be sent now. The change keeps its place (it is ordered by when it was made).
  Future<void> retry(int id) => _write(
    id,
    const SyncTasksCompanion(status: Value(SyncTaskStatus.pending), nextAttemptAt: Value(null), lastError: Value(null)),
  );

  Future<void> retryAllFailed() =>
      (_db.update(_tasks)..where((t) => t.status.equalsValue(SyncTaskStatus.failed))).write(
        SyncTasksCompanion(
          status: const Value(SyncTaskStatus.pending),
          nextAttemptAt: const Value(null),
          lastError: const Value(null),
          updatedAt: Value(DateTime.now()),
        ),
      );

  /// Drops the change; it never reaches the server.
  Future<void> discard(int id) => (_db.delete(_tasks)..where((t) => t.id.equals(id))).go();

  /// A change left `running` by an app that was closed mid-send goes back in line.
  Future<void> recoverInterrupted() =>
      (_db.update(_tasks)..where((t) => t.status.equalsValue(SyncTaskStatus.running))).write(
        const SyncTasksCompanion(status: Value(SyncTaskStatus.pending)),
      );

  /// The change with [operationId], or null once it has reached the server (or was discarded).
  Future<SyncTask?> find(String operationId) =>
      (_db.select(_tasks)..where((t) => t.operationId.equals(operationId))).getSingleOrNull();

  /// The server's id for a record made offline, once its create has gone through.
  Future<String?> serverIdOf(String localId) async {
    final row = await (_db.select(_db.idMappings)..where((t) => t.localId.equals(localId))).getSingleOrNull();
    return row?.serverId;
  }

  /// Whether a change about [localId] was set aside as failed (so what depends on it must wait).
  Future<bool> hasFailed(String localId) async {
    final row =
        await (_db.select(_tasks)
              ..where((t) => t.localId.equals(localId) & t.status.equalsValue(SyncTaskStatus.failed))
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  /// Every change still in the queue, oldest first.
  Stream<List<SyncTask>> watchAll() =>
      (_db.select(_tasks)..orderBy([(t) => OrderingTerm.asc(t.id)])).watch();

  /// The changes about [entity] still waiting — e.g. to show records made offline in a list,
  /// marked "not synced".
  Stream<List<SyncTask>> watchEntity(String entity) =>
      (_db.select(_tasks)
            ..where((t) => t.entity.equals(entity))
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .watch();

  Stream<int> watchCount(SyncTaskStatus status) {
    final count = _tasks.id.count();
    final query = _db.selectOnly(_tasks)
      ..addColumns([count])
      ..where(_tasks.status.equalsValue(status));
    return query.map((row) => row.read(count) ?? 0).watchSingle();
  }

  Future<int> countWaiting() async {
    final count = _tasks.id.count();
    final query = _db.selectOnly(_tasks)
      ..addColumns([count])
      ..where(_tasks.status.equalsValue(SyncTaskStatus.failed).not());
    return await query.map((row) => row.read(count) ?? 0).getSingle();
  }

  Future<void> _write(int id, SyncTasksCompanion changes) =>
      (_db.update(_tasks)..where((t) => t.id.equals(id))).write(changes.copyWith(updatedAt: Value(DateTime.now())));
}
