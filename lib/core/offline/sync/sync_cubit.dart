import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/offline/database/app_database.dart';
import 'package:secondary_sales/core/offline/sync/sync_engine.dart';
import 'package:secondary_sales/core/offline/sync/sync_queue.dart';

/// The outbox at a glance, for the banner, the drawer and the Sync page.
class SyncState extends Equatable {
  /// Changes waiting to be sent.
  final int pending;

  /// Changes the server turned down, waiting for the user.
  final int failed;

  final bool syncing;

  final DateTime? lastSyncedAt;

  const SyncState({this.pending = 0, this.failed = 0, this.syncing = false, this.lastSyncedAt});

  bool get isClear => pending == 0 && failed == 0;

  SyncState copyWith({int? pending, int? failed, bool? syncing, DateTime? lastSyncedAt}) => SyncState(
    pending: pending ?? this.pending,
    failed: failed ?? this.failed,
    syncing: syncing ?? this.syncing,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
  );

  @override
  List<Object?> get props => [pending, failed, syncing, lastSyncedAt];
}

/// One app-wide instance (a DI singleton, provided in `App`), live from the database.
class SyncCubit extends Cubit<SyncState> {
  SyncCubit({required SyncQueue queue, required SyncEngine engine})
    : _queue = queue,
      _engine = engine,
      super(SyncState(lastSyncedAt: engine.progress.lastSyncedAt)) {
    _subscriptions = [
      // Pending counts `running` too: from the user's side both are "not on the server yet".
      _queue.watchCount(SyncTaskStatus.pending).listen((n) {
        _waiting = n;
        _set(() => state.copyWith(pending: _waiting + _running));
      }),
      _queue.watchCount(SyncTaskStatus.running).listen((n) {
        _running = n;
        _set(() => state.copyWith(pending: _waiting + _running));
      }),
      _queue.watchCount(SyncTaskStatus.failed).listen((n) => _set(() => state.copyWith(failed: n))),
      _engine.progressStream.listen(
        (p) => _set(() => SyncState(
          pending: state.pending,
          failed: state.failed,
          syncing: p.running,
          lastSyncedAt: p.lastSyncedAt,
        )),
      ),
    ];
  }

  final SyncQueue _queue;
  final SyncEngine _engine;
  late final List<StreamSubscription<Object?>> _subscriptions;

  int _waiting = 0;
  int _running = 0;

  void _set(SyncState Function() next) {
    if (!isClosed) emit(next());
  }

  Future<void> syncNow() => _engine.syncNow();

  Future<void> retry(int id) async {
    await _queue.retry(id);
    _engine.schedule(delay: Duration.zero);
  }

  Future<void> retryAllFailed() async {
    await _queue.retryAllFailed();
    _engine.schedule(delay: Duration.zero);
  }

  Future<void> discard(int id) => _queue.discard(id);

  @override
  Future<void> close() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    return super.close();
  }
}
