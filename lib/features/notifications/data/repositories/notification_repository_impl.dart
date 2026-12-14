import 'package:dartz/dartz.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/notifications/domain/entities/app_notification.dart';
import 'package:gbserp/features/notifications/domain/repositories/notification_repository.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/domain/repositories/sales_order_repository.dart';

/// The user's notifications, made from their own sales orders on the server over the last 30 days
/// (approved, cancelled, waiting on the zone, cleared for delivery, needing acceptance), so tapping
/// one opens the order. Read marks live in memory; anything older than three days starts read.
class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl({required SalesOrderRepository salesOrders}) : _salesOrders = salesOrders;

  final SalesOrderRepository _salesOrders;
  final Set<String> _read = {};
  List<AppNotification> _last = const [];

  @override
  Future<Either<Failure, List<AppNotification>>> getNotifications() async {
    // From the start of a day, so the same question is asked all day (and its answer kept offline).
    final now = DateTime.now();
    final result = await _salesOrders.getSalesSince(DateTime(now.year, now.month, now.day - 30));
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
            if (o.status == SalesOrderStatus.approved) make(o, NotificationKind.orderApproved, o.approvedAt ?? o.date),
            if (o.deliveryAuth == DeliveryAuthStatus.approved)
              make(o, NotificationKind.deliveryApproved, (o.approvedAt ?? o.date).add(const Duration(hours: 20))),
            if (o.status == SalesOrderStatus.cancelled)
              make(o, NotificationKind.orderCancelled, o.date.add(const Duration(hours: 1))),
            if (o.status == SalesOrderStatus.zonalApproval)
              make(o, NotificationKind.zonalApproval, o.date.add(const Duration(hours: 2))),
            if (o.status == SalesOrderStatus.salesApproval && o.causeCount > 0)
              make(o, NotificationKind.needsAcceptance, o.date.add(const Duration(minutes: 5)), count: o.causeCount),
          ],
      ]..sort((a, b) => b.at.compareTo(a.at));
      return _last = list;
    });
  }

  @override
  Future<Either<Failure, Unit>> markRead(String id) async {
    _read.add(id);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> markAllRead() async {
    _read.addAll(_last.map((n) => n.id));
    return const Right(unit);
  }
}
