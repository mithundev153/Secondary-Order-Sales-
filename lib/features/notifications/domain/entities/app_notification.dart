import 'package:equatable/equatable.dart';

/// What a notification is about. The words are built on the phone from the kind and the order, so
/// they follow the app's language.
enum NotificationKind {
  /// The order is on the server as a draft (made on the web, in the app, or sent from the phone).
  orderDraft,

  /// Sent for sales approval and waiting.
  orderSubmitted,

  /// The order passed approval.
  orderApproved,

  /// The order was cancelled.
  orderCancelled,

  /// Sales approved it; the zone has to agree too.
  zonalApproval,

  /// The delivery authorisation came through: the goods can go out.
  deliveryApproved,

  /// Waiting in Sales Approval with causes a manager has to accept.
  needsAcceptance,
}

/// One notification: an update on one of the user's sales orders.
class AppNotification extends Equatable {
  final String id;
  final NotificationKind kind;
  final DateTime at;
  final bool read;

  /// The order it is about (opens its details), with its number and customer for the text.
  final int orderId;
  final String orderNumber;
  final String customerName;

  /// For [NotificationKind.needsAcceptance]: how many causes wait.
  final int count;

  const AppNotification({
    required this.id,
    required this.kind,
    required this.at,
    required this.orderId,
    required this.orderNumber,
    required this.customerName,
    this.read = false,
    this.count = 0,
  });

  AppNotification markedRead() => AppNotification(
    id: id,
    kind: kind,
    at: at,
    orderId: orderId,
    orderNumber: orderNumber,
    customerName: customerName,
    read: true,
    count: count,
  );

  @override
  List<Object?> get props => [id, kind, at, read, orderId, orderNumber, customerName, count];
}
