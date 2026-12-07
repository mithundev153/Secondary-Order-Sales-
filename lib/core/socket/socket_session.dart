import 'dart:async';

import 'package:secondary_sales/core/socket/socket_client.dart';

/// Keeps the socket up exactly while a real session is open:
///
/// - signed in (online) → connect; log out / session expired / offline sign-in → disconnect;
/// - each [reconnects] tick (network back, app back on screen) → try again at once.
///
/// Bound once from `main`, so no page has to think about the connection.
class SocketSession {
  SocketSession({required SocketClient client, required Stream<void> reconnects})
    : _client = client,
      _reconnects = reconnects;

  final SocketClient _client;
  final Stream<void> _reconnects;

  StreamSubscription<bool>? _sessionSub;
  StreamSubscription<void>? _reconnectSub;

  /// [signedIn]: whether there is a session the server knows (not an offline sign-in).
  void bind(Stream<bool> signedIn) {
    _sessionSub?.cancel();
    _sessionSub = signedIn.distinct().listen((on) => on ? _client.connect() : _client.disconnect());
    _reconnectSub ??= _reconnects.listen((_) => _client.retryNow());
  }

  Future<void> dispose() async {
    await _sessionSub?.cancel();
    await _reconnectSub?.cancel();
  }
}
