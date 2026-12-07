import 'package:dartz/dartz.dart';
import 'package:secondary_sales/core/base/guard.dart';
import 'package:secondary_sales/core/common/auth/auth_session.dart';
import 'package:secondary_sales/core/base/paged.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/core/network/network_status.dart';
import 'package:secondary_sales/core/offline/cache/cache_store.dart';
import 'package:secondary_sales/core/offline/database/app_database.dart';
import 'package:secondary_sales/core/offline/sync/local_id.dart';
import 'package:secondary_sales/core/offline/sync/sync_engine.dart';
import 'package:secondary_sales/core/offline/sync/sync_queue.dart';

/// Where a read takes its data from.
enum FetchPolicy {
  /// The server; the saved copy when the phone is offline or the server can't be reached.
  /// The default — fresh when possible, never empty-handed offline.
  networkFirst,

  /// The saved copy while it is younger than `maxAge`, else the server. For data that rarely
  /// changes (categories, settings, units).
  cacheFirst,

  /// Only the saved copy. For a screen that must open instantly, or works fully offline.
  cacheOnly,

  /// Only the server (and the answer is saved for later). For pull to refresh.
  networkOnly,
}

/// What happened to a change sent with [OfflineFirst.submit].
enum SubmitOutcome {
  /// The server has it.
  sent,

  /// Saved on the phone; it goes out by itself when the server can be reached.
  queued,
}

/// Failure token when the phone is offline and nothing was saved for the screen yet.
const offlineNoDataToken = 'errorOfflineNoData';

/// What a repository needs to work offline, in one object:
///
/// **Reads** — [read] and [readPage] answer from the server and save the answer; offline they
/// answer from what was saved.
///
/// **Writes** — [enqueue] puts the change in the outbox and returns at once; the sync engine sends
/// it when it can (right away when online).
///
/// ```dart
/// class OrderRepositoryImpl implements OrderRepository {
///   OrderRepositoryImpl({required this.remote, required this.offline});
///   final OrderRemoteDataSource remote;
///   final OfflineFirst offline;
///
///   @override
///   Future<Either<Failure, Paged<Order>>> getOrders({required int page}) => offline.readPage(
///     key: 'orders',
///     page: page,
///     remote: () => remote.getOrders(page: page),
///     toJson: (order) => order.toJson(),
///     fromJson: OrderModel.fromJson,
///   );
///
///   @override
///   Future<Either<Failure, String>> createOrder(OrderDraft draft) {
///     final id = LocalId.create();
///     return offline.enqueue(SyncRequest.create(
///       entity: 'order',
///       endpoint: ApiEndpoints.orders,
///       body: {...draft.toJson(), 'client_uuid': id},
///       localId: id,
///       label: 'Order for ${draft.outletName}',
///     ), then: () => id);
///   }
/// }
/// ```
class OfflineFirst {
  OfflineFirst({
    required CacheStore cache,
    required SyncQueue queue,
    required SyncEngine engine,
    required NetworkStatus networkStatus,
    required AuthSession authSession,
  }) : _cache = cache,
       _queue = queue,
       _engine = engine,
       _networkStatus = networkStatus,
       _authSession = authSession;

  final CacheStore _cache;
  final SyncQueue _queue;
  final SyncEngine _engine;
  final NetworkStatus _networkStatus;
  final AuthSession _authSession;

  CacheStore get cache => _cache;

  SyncQueue get queue => _queue;

  /// One value (a detail, a summary, a settings object) under [key].
  Future<Either<Failure, T>> read<T>({
    required String key,
    required Future<T> Function() remote,
    required Object? Function(T value) toJson,
    required T Function(Map<String, dynamic> json) fromJson,
    FetchPolicy policy = FetchPolicy.networkFirst,
    Duration maxAge = const Duration(minutes: 10),
  }) async {
    final result = await readCached<T>(
      key: key,
      remote: remote,
      toJson: toJson,
      fromJson: fromJson,
      policy: policy,
      maxAge: maxAge,
    );
    return result.map((cached) => cached.data);
  }

  /// Like [read], with when it was saved and whether it came off the phone — for a screen that
  /// says "Saved at 9:14 AM".
  Future<Either<Failure, Cached<T>>> readCached<T>({
    required String key,
    required Future<T> Function() remote,
    required Object? Function(T value) toJson,
    required T Function(Map<String, dynamic> json) fromJson,
    FetchPolicy policy = FetchPolicy.networkFirst,
    Duration maxAge = const Duration(minutes: 10),
  }) {
    return _read<T>(
      key: key,
      remote: remote,
      save: (value) => _cache.write(key, toJson(value)),
      load: () async {
        final saved = await _cache.read(key);
        if (saved == null) return null;
        final json = saved.data;
        return json is Map<String, dynamic> ? Cached(fromJson(json), saved.savedAt) : null;
      },
      policy: policy,
      maxAge: maxAge,
    );
  }

  /// One page of a list under [key] (pages are kept as `key|page=N`). Loading page 1 from the
  /// server drops the pages saved after it, so an offline list never mixes old and new pages.
  Future<Either<Failure, Paged<T>>> readPage<T>({
    required String key,
    required int page,
    required Future<Paged<T>> Function() remote,
    required Map<String, dynamic> Function(T item) toJson,
    required T Function(Map<String, dynamic> json) fromJson,
    FetchPolicy policy = FetchPolicy.networkFirst,
    Duration maxAge = const Duration(minutes: 10),
  }) async {
    final pageKey = '$key|page=$page';
    final result = await _read<Paged<T>>(
      key: pageKey,
      remote: remote,
      save: (paged) async {
        if (page == 1) await _cache.removePrefix('$key|page=');
        await _cache.write(pageKey, {
          'items': paged.items.map(toJson).toList(),
          'page': paged.page,
          'per_page': paged.perPage,
          'total': paged.total,
          'has_more': paged.hasMore,
        });
      },
      load: () async {
        final saved = await _cache.read(pageKey);
        final json = saved?.data;
        if (saved == null || json is! Map<String, dynamic>) return null;
        final items = (json['items'] as List? ?? const []).whereType<Map<String, dynamic>>().map(fromJson).toList();
        return Cached(
          Paged<T>(
            items: items,
            page: json['page'] as int? ?? page,
            perPage: json['per_page'] as int? ?? 20,
            total: json['total'] as int? ?? items.length,
            hasMore: json['has_more'] as bool? ?? false,
          ),
          saved.savedAt,
        );
      },
      policy: policy,
      maxAge: maxAge,
    );
    return result.map((cached) => cached.data);
  }

  /// Puts [request] in the outbox and starts a sync. Returns [then]'s value — usually the record's
  /// local id — or the operation id when there is no [then].
  Future<Either<Failure, R>> enqueue<R>(SyncRequest request, {R Function()? then}) async {
    try {
      final operationId = await _queue.add(request);
      _engine.schedule();
      return Right(then != null ? then() : operationId as R);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  /// For a form: like [enqueue], and when the server can be reached it waits for the answer, so the
  /// form can show it at once —
  ///
  /// - `Right(sent)`: the server took it;
  /// - `Right(queued)`: offline (or the server didn't answer): it waits in the outbox and syncs later;
  /// - `Left(failure)`: the server turned it down (e.g. not enough leave balance). It is taken off the
  ///   outbox, so the user fixes the form and submits again.
  Future<Either<Failure, SubmitOutcome>> submit(SyncRequest request) async {
    final String operationId;
    try {
      operationId = await _queue.add(request);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }

    if (!await _canReachServer()) {
      _engine.schedule();
      return const Right(SubmitOutcome.queued);
    }

    // A run already going may have started before this change was added: a second run takes it.
    for (var run = 0; run < 2; run++) {
      await _engine.syncNow();
      final task = await _queue.find(operationId);
      if (task == null) return const Right(SubmitOutcome.sent);
      if (task.status == SyncTaskStatus.failed) {
        await _queue.discard(task.id);
        return Left(ServerFailure(task.lastError ?? 'syncRejected'));
      }
      if (task.attempts > 0) break; // tried and will retry later: queued
    }
    return const Right(SubmitOutcome.queued);
  }

  /// A new local id — shorthand for [LocalId.create].
  String newLocalId() => LocalId.create();

  /// The server can be asked: a network, and a session to ask with. An offline sign-in has no
  /// session yet, so it reads from the phone like being offline.
  Future<bool> _canReachServer() async => await _networkStatus.isOnline() && await _authSession.isSignedIn();

  Future<Either<Failure, Cached<T>>> _read<T>({
    required String key,
    required Future<T> Function() remote,
    required Future<void> Function(T value) save,
    required Future<Cached<T>?> Function() load,
    required FetchPolicy policy,
    required Duration maxAge,
  }) async {
    Future<Either<Failure, Cached<T>>> fromCache(Failure whenMissing) async {
      try {
        final saved = await load();
        return saved == null ? Left(whenMissing) : Right(saved);
      } catch (_) {
        // A saved copy that no longer fits the model (the app was updated) counts as missing.
        return Left(whenMissing);
      }
    }

    Future<Either<Failure, Cached<T>>> fromServer() => guard<Cached<T>>(() async {
      final value = await remote();
      try {
        await save(value);
      } catch (_) {
        // Not saving must never cost the user the answer they just got.
      }
      return Cached.fresh(value);
    });

    switch (policy) {
      case FetchPolicy.cacheOnly:
        return fromCache(const OfflineDataMissingFailure(offlineNoDataToken));

      case FetchPolicy.networkOnly:
        return fromServer();

      case FetchPolicy.cacheFirst:
        final saved = await _safeLoad(load);
        if (saved != null && !saved.isOlderThan(maxAge)) return Right(saved);
        if (!await _canReachServer()) {
          return saved != null ? Right(saved) : const Left(OfflineDataMissingFailure(offlineNoDataToken));
        }
        final fresh = await fromServer();
        // A failed refresh of something we still have keeps what we have.
        return fresh.isLeft() && saved != null ? Right(saved) : fresh;

      case FetchPolicy.networkFirst:
        if (!await _canReachServer()) return fromCache(const OfflineDataMissingFailure(offlineNoDataToken));
        final fresh = await fromServer();
        // No answer from the server: the saved copy. Any other failure is real and is shown.
        return fresh.fold<Future<Either<Failure, Cached<T>>>>(
          (failure) async => failure is NetworkFailure ? fromCache(failure) : Left(failure),
          (value) async => Right(value),
        );
    }
  }

  static Future<Cached<T>?> _safeLoad<T>(Future<Cached<T>?> Function() load) async {
    try {
      return await load();
    } catch (_) {
      return null;
    }
  }
}
