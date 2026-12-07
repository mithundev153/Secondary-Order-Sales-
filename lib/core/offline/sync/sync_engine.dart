import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:secondary_sales/core/common/auth/auth_session.dart';
import 'package:secondary_sales/core/common/lifecycle/app_return_listener.dart';
import 'package:secondary_sales/core/network/network_status.dart';
import 'package:secondary_sales/core/offline/database/app_database.dart';
import 'package:secondary_sales/core/offline/sync/backoff.dart';
import 'package:secondary_sales/core/offline/sync/local_id.dart';
import 'package:secondary_sales/core/offline/sync/sync_queue.dart';
import 'package:secondary_sales/core/offline/sync/sync_sender.dart';

/// What the engine is doing, for the UI.
class SyncProgress {
  final bool running;
  final DateTime? lastSyncedAt;

  const SyncProgress({this.running = false, this.lastSyncedAt});
}

/// Sends the outbox to the server, oldest change first, whenever it can:
///
/// - right after a change is queued (`schedule`),
/// - when the phone comes back online,
/// - when the app comes back to the screen,
/// - every [interval] while the app is open,
/// - and when the user taps "Sync now".
///
/// One run at a time — a call while a run is going joins it. Order is kept: a change waiting for
/// its retry holds the ones behind it, so an update never overtakes its create. A change the server
/// turns down is set aside (it does not block the rest) and shown on the Sync page.
class SyncEngine {
  SyncEngine({
    required SyncQueue queue,
    required SyncSender sender,
    required NetworkStatus networkStatus,
    required Connectivity connectivity,
    required AuthSession authSession,
    this.interval = const Duration(minutes: 15),
    this.maxAttempts = 10,
  }) : _queue = queue,
       _sender = sender,
       _networkStatus = networkStatus,
       _connectivity = connectivity,
       _authSession = authSession;

  final SyncQueue _queue;
  final SyncSender _sender;
  final NetworkStatus _networkStatus;
  final Connectivity _connectivity;
  final AuthSession _authSession;

  /// How often a run is tried while the app is open, as a safety net.
  final Duration interval;

  /// Tries before a change that keeps failing on the server's side (5xx) is set aside. Having no
  /// network never counts towards it.
  final int maxAttempts;

  final _progress = StreamController<SyncProgress>.broadcast();
  SyncProgress _current = const SyncProgress();

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  AppReturnListener? _returnListener;
  Timer? _periodic;
  Timer? _retryTimer;
  Timer? _debounce;

  Future<void>? _run;
  bool _paused = false;
  bool _started = false;

  SyncProgress get progress => _current;

  Stream<SyncProgress> get progressStream => _progress.stream;

  /// Starts listening for the moments to sync. Called once, from `main`.
  Future<void> start() async {
    if (_started) return;
    _started = true;

    await _queue.recoverInterrupted();

    _connectivitySub = _connectivity.onConnectivityChanged.listen((results) {
      if (results.any((r) => r != ConnectivityResult.none)) schedule();
    });
    _returnListener = AppReturnListener(onReturn: schedule);
    _periodic = Timer.periodic(interval, (_) => schedule());

    schedule();
  }

  /// A run soon — a short wait lets a burst of changes go out in one run.
  void schedule({Duration delay = const Duration(milliseconds: 400)}) {
    _debounce?.cancel();
    _debounce = Timer(delay, () => unawaited(syncNow()));
  }

  /// A run now; completes when it is over. Joins the run already going, if any.
  Future<void> syncNow() {
    if (_paused) return Future.value();
    return _run ??= _runQueue().whenComplete(() => _run = null);
  }

  /// Runs [action] with syncing held off — e.g. emptying the database at log out, so no change is
  /// sent half-way through.
  Future<T> pauseWhile<T>(Future<T> Function() action) async {
    _paused = true;
    _retryTimer?.cancel();
    try {
      await _run;
      return await action();
    } finally {
      _paused = false;
    }
  }

  Future<void> _runQueue() async {
    if (!await _networkStatus.isOnline()) return;
    if (!await _authSession.isSignedIn()) return;

    _emit(SyncProgress(running: true, lastSyncedAt: _current.lastSyncedAt));
    var finished = true;
    try {
      while (!_paused) {
        final task = await _queue.head();
        if (task == null) break;

        final wait = task.nextAttemptAt;
        if (wait != null && wait.isAfter(DateTime.now())) {
          _retryAt(wait);
          finished = false;
          break;
        }

        final keepGoing = await _sendOne(task);
        if (!keepGoing) {
          finished = false;
          break;
        }
      }
    } catch (error, stack) {
      finished = false;
      developer.log('Sync run failed', error: error, stackTrace: stack, name: 'sync');
    } finally {
      _emit(SyncProgress(lastSyncedAt: finished ? DateTime.now() : _current.lastSyncedAt));
    }
  }

  /// Sends [task]. Returns whether the run should go on to the next change.
  Future<bool> _sendOne(SyncTask task) async {
    // A change about a record made offline needs that record's server id first.
    final refs = {...LocalId.refsIn(task.endpoint), ...LocalId.refsIn(task.body ?? '')};
    final ids = <String, String>{};
    for (final localId in refs) {
      final serverId = await _queue.serverIdOf(localId);
      if (serverId != null) {
        ids[localId] = serverId;
      } else {
        // Its create is set aside as failed, or never gave an id: this one waits with it.
        final reason = await _queue.hasFailed(localId) ? 'syncBlocked' : 'syncMissingServerId';
        await _queue.fail(task, error: reason);
        return true;
      }
    }

    final endpoint = LocalId.fill(task.endpoint, (id) => ids[id]);
    final body = task.body == null ? null : LocalId.fillJson(jsonDecode(task.body!), (id) => ids[id]);

    await _queue.markRunning(task);
    final outcome = await _sender.send(
      method: task.method,
      endpoint: endpoint,
      body: body,
      operationId: task.operationId,
    );

    switch (outcome) {
      case SyncDone(:final serverId):
        await _queue.complete(task, serverId: serverId);
        return true;

      case SyncRejected(:final reason):
        await _queue.fail(task, error: reason);
        return true;

      case SyncSignedOut():
        await _queue.retryAt(task, DateTime.now(), error: 'sessionExpired', countAttempt: false);
        return false;

      case SyncRetryLater(:final reason, :final offline):
        if (!offline && task.attempts + 1 >= maxAttempts) {
          await _queue.fail(task, error: reason);
          return true;
        }
        if (offline) {
          // No wait: the connectivity listener starts the next run the moment the phone is back.
          await _queue.retryAt(task, DateTime.now(), error: reason, countAttempt: false);
          return false;
        }
        final at = DateTime.now().add(Backoff.after(task.attempts + 1));
        await _queue.retryAt(task, at, error: reason);
        _retryAt(at);
        return false;
    }
  }

  void _retryAt(DateTime at) {
    _retryTimer?.cancel();
    final wait = at.difference(DateTime.now());
    _retryTimer = Timer(wait.isNegative ? Duration.zero : wait, schedule);
  }

  void _emit(SyncProgress progress) {
    _current = progress;
    if (!_progress.isClosed) _progress.add(progress);
  }

  Future<void> dispose() async {
    _started = false;
    _debounce?.cancel();
    _retryTimer?.cancel();
    _periodic?.cancel();
    await _connectivitySub?.cancel();
    _returnListener?.dispose();
    await _progress.close();
  }
}
