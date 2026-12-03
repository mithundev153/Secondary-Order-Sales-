/// Every Socket.IO event name the app listens to or sends, in one place — like `ApiEndpoints`.
///
/// Add a feature's events here, grouped under a comment with its name, e.g.:
///
/// ```dart
/// /// Orders
/// static const orderUpdated = 'order.updated';
/// static const orderLock = 'order.lock';
/// ```
abstract final class SocketEvents {
  // @generator:socket-events (keep this line)
}
