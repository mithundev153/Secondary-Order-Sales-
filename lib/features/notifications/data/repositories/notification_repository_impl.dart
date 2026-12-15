import 'package:dartz/dartz.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/notifications/data/datasources/notification_read_store.dart';
import 'package:gbserp/features/notifications/domain/entities/app_notification.dart';
import 'package:gbserp/features/notifications/domain/repositories/notification_repository.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/domain/repositories/sales_order_repository.dart';

/// The user's notifications, made from their own sales orders on the server over the last 30 days
/// (approved, cancelled, waiting on the zone, cleared for delivery, needing acceptance), so tapping
/// one opens the order. Read marks are kept on the phone per user ([NotificationReadStore]), so they
/// survive log out, clearing the cache and restarts; anything older than three days starts read.
class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl({
    required SalesOrderRepository salesOrders,
    required Future<int?> Function() currentUserId,
    NotificationReadStore? readStore,
  }) : _salesOrders = salesOrders,
       _uid = currentUserId,
       _store = readStore ?? NotificationReadStore();

  final SalesOrderRepository _salesOrders;
  final Future<int?> Function() _uid;
  final NotificationReadStore _store;
  final Set<String> _read = {};
  List<AppNotification> _last = const [];

  /// The user whose read marks are in [_read].
  int? _readFor;

  /// Loads the signed-in user's read marks (again when another user signs in).
  Future<int?> _ensureRead() async {
    final uid = await _uid();
    if (uid != null && uid != _readFor) {
      _read
        ..clear()
        ..addAll(await _store.load(uid));
      _readFor = uid;
    }
    return uid;
  }

  Future<void> _saveRead() async {
    final uid = await _ensureRead();
    if (uid != null) await _store.save(uid, _read);
  }

  @override
  Future<Either<Failure, List<AppNotification>>> getNotifications() async {
    await _ensureRead();
    // From the start of a day, so the same question is asked all day (and its answer kept offline).
    // The dashboard's own request (six months from the start of a month): the same question all
    // month, so its answer is on the phone even when the server can't be reached. The last 30
    // days are picked from it here.
    final now = DateTime.now();
    final since = DateTime(now.year, now.month, now.day - 30);
    final result = (await _salesOrders.getSalesSince(DateTime(now.year, now.month - 5)))
        .map((orders) => [for (final o in orders) if (!o.date.isBefore(since)) o]);
    return result.map((orders) {
      final oldEnough = DateTime.now().subtract(const Duration(days: 3));
      AppNotification make(SalesOrder o, NotificationKind kind, DateTime at, {int count = 0}) {
        final id = '${kind.name}-${o.id}';
        final read = _read.contains(id) || at.isBefore(oldEnough);
        return AppNotification(
          id: id,
          kind: kind,
          at: at,
          orderId: o.id,
          orderNumber: o.number,
          customerName: o.customerName,
          read: read,
          count: count,
        );
      }

      final list = <AppNotification>[
        for (final o in orders)
          if (!o.savedOnPhone) ...[
            // When it happened, as the server says: made (created), changed last (updated), approved.
            if (o.status == SalesOrderStatus.draft) make(o, NotificationKind.orderDraft, o.createdAt ?? o.date),
            if (o.status == SalesOrderStatus.salesApproval && o.causeCount == 0)
              make(o, NotificationKind.orderSubmitted, o.updatedAt ?? o.date),
            if (o.status == SalesOrderStatus.salesApproval && o.causeCount > 0)
              make(o, NotificationKind.needsAcceptance, o.updatedAt ?? o.date, count: o.causeCount),
            if (o.status == SalesOrderStatus.zonalApproval)
              make(o, NotificationKind.zonalApproval, o.updatedAt ?? o.date),
            if (o.status == SalesOrderStatus.approved)
              make(o, NotificationKind.orderApproved, o.approvedAt ?? o.updatedAt ?? o.date),
            if (o.deliveryAuth == DeliveryAuthStatus.approved)
              make(o, NotificationKind.deliveryApproved, o.updatedAt ?? o.approvedAt ?? o.date),
            if (o.status == SalesOrderStatus.cancelled)
              make(o, NotificationKind.orderCancelled, o.updatedAt ?? o.date),
          ],
      ]..sort((a, b) => b.at.compareTo(a.at));
      return _last = list;
    });
  }

  @override
  Future<Either<Failure, Unit>> markRead(String id) async {
    await _ensureRead();
    _read.add(id);
    await _saveRead();
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> markAllRead() async {
    await _ensureRead();
    _read.addAll(_last.map((n) => n.id));
    await _saveRead();
    return const Right(unit);
  }
}
