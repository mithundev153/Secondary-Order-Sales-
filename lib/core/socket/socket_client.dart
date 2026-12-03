import 'dart:async';
import 'dart:developer' as developer;
import 'dart:math';

import 'package:socket_io_client/socket_io_client.dart' as io;

/// Where the live connection stands.
enum SocketStatus {
  /// Not wanted: no one is signed in (or signed in offline only).
  off,

  /// First try to connect.
  connecting,

  connected,

  /// Lost, and trying again (with a growing wait).
  reconnecting,

  /// The server turned the token down, or there is none. Tried again with a fresh token.
  unauthorized,
}

/// Thrown by [SocketClient.emitWithAck] when there is no connection to send on.
class SocketNotConnectedException implements Exception {
  const SocketNotConnectedException();

  @override
  String toString() => 'SocketNotConnectedException';
}

/// The app's one Socket.IO connection.
///
/// - **Auth**: every connect sends a fresh access token — `auth: {token}` and an `Authorization`
///   header — taken from [token] (the API client's, refreshed when about to expire).
/// - **Reconnect**: its own, 1 s → 2 s → 4 s … up to 30 s, each try with a new token; and at once on
///   [retryNow] (network back, app back on screen).
/// - **Events**: [on] gives a stream that keeps working across reconnects — listen once in a
///   repository, never re-subscribe after a drop.
///
/// ```dart
/// socket.on('order.updated').listen((data) => ...);
/// socket.emit('typing', {'chat_id': 7});
/// final reply = await socket.emitWithAck('order.lock', {'id': 42});
/// ```
class SocketClient {
  SocketClient({
    required this.url,
    required Future<String?> Function() token,
    this.path = '/socket.io',
    this.headers = const {},
    this.maxWait = const Duration(seconds: 30),
  }) : _token = token;

  final String url;
  final String path;

  /// Extra headers on the handshake (e.g. device id).
  final Map<String, String> headers;

  /// The longest wait between reconnect tries.
  final Duration maxWait;

  final Future<String?> Function() _token;

  final _status = StreamController<SocketStatus>.broadcast();
  final _events = <String, StreamController<Object?>>{};
  final _random = Random();

  io.Socket? _socket;
  SocketStatus _current = SocketStatus.off;
  bool _wanted = false;
  int _attempt = 0;
  int _generation = 0;
  Timer? _retry;

  SocketStatus get status => _current;

  Stream<SocketStatus> get statusStream => _status.stream;

  bool get isConnected => _socket?.connected ?? false;

  /// Starts the connection and keeps it up until [disconnect]. Calling it again does nothing.
  Future<void> connect() async {
    if (_wanted) return;
    _wanted = true;
    _attempt = 0;
    await _open();
  }

  /// Closes the connection and stops reconnecting.
  Future<void> disconnect() async {
    _wanted = false;
    _generation++;
    _retry?.cancel();
    _closeSocket();
    _set(SocketStatus.off);
  }

  /// Try again now instead of waiting — e.g. the network came back.
  void retryNow() {
    if (!_wanted || isConnected || _current == SocketStatus.connecting) return;
    _retry?.cancel();
    unawaited(_open());
  }

  /// The [event]'s payloads, across every reconnect.
  Stream<Object?> on(String event) {
    final existing = _events[event];
    if (existing != null) return existing.stream;

    final controller = StreamController<Object?>.broadcast();
    _events[event] = controller;
    _socket?.on(event, (data) => _deliver(event, data));
    return controller.stream;
  }

  /// Sends [event]. Returns false when there is no connection (nothing is queued — important
  /// changes go through the outbox over HTTP instead).
  bool emit(String event, [Object? data]) {
    final socket = _socket;
    if (socket == null || !socket.connected) return false;
    socket.emit(event, data);
    return true;
  }

  /// Sends [event] and waits for the server's acknowledgement.
  ///
  /// Throws [SocketNotConnectedException] without a connection, [TimeoutException] when no answer
  /// comes in [timeout].
  Future<Object?> emitWithAck(String event, Object? data, {Duration timeout = const Duration(seconds: 10)}) {
    final socket = _socket;
    if (socket == null || !socket.connected) return Future.error(const SocketNotConnectedException());

    final reply = Completer<Object?>();
    socket.emitWithAck(
      event,
      data,
      ack: (Object? response) {
        if (!reply.isCompleted) reply.complete(response);
      },
    );
    return reply.future.timeout(timeout);
  }

  Future<void> _open() async {
    if (!_wanted) return;
    final generation = ++_generation;
    _set(_attempt == 0 ? SocketStatus.connecting : SocketStatus.reconnecting);

    final token = await _token();
    if (!_wanted || generation != _generation) return;
    if (token == null || token.isEmpty) {
      // Signed out meanwhile, or the session is over: wait for the next sign-in / retryNow.
      _set(SocketStatus.unauthorized);
      return;
    }

    _closeSocket();
    final socket = io.io(
      url,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setPath(path)
          .setAuth({'token': token})
          .setExtraHeaders({...headers, 'Authorization': 'Bearer $token'})
          .disableAutoConnect()
          // Reconnecting is done here, so each try carries a fresh token.
          .disableReconnection()
          .enableForceNew()
          .build(),
    );

    socket.onConnect((_) {
      if (generation != _generation) return;
      _attempt = 0;
      _set(SocketStatus.connected);
    });

    socket.on('connect_error', (error) {
      if (generation != _generation) return;
      _log('connect error: $error');
      _scheduleRetry(unauthorized: _isAuthError(error));
    });

    socket.onDisconnect((reason) {
      if (generation != _generation) return;
      _log('disconnected: $reason');
      if (!_wanted) return _set(SocketStatus.off);
      // 'io server disconnect': the server closed it on purpose, often a token it stopped accepting.
      _scheduleRetry(unauthorized: reason == 'io server disconnect');
    });

    for (final event in _events.keys) {
      socket.on(event, (data) => _deliver(event, data));
    }

    _socket = socket;
    socket.connect();
  }

  void _scheduleRetry({required bool unauthorized}) {
    if (!_wanted) return;
    _closeSocket();
    _attempt++;
    _set(unauthorized ? SocketStatus.unauthorized : SocketStatus.reconnecting);

    _retry?.cancel();
    _retry = Timer(waitBefore(_attempt, maxWait: maxWait, random: _random), () => unawaited(_open()));
  }

  /// 1 s, 2 s, 4 s … up to [maxWait], ±20 %.
  static Duration waitBefore(int attempt, {Duration maxWait = const Duration(seconds: 30), Random? random}) {
    final exponent = (attempt - 1).clamp(0, 10);
    final ms = min(1000 * pow(2, exponent).toInt(), maxWait.inMilliseconds);
    final jitter = 0.8 + (random ?? Random()).nextDouble() * 0.4;
    return Duration(milliseconds: min((ms * jitter).round(), maxWait.inMilliseconds));
  }

  static bool _isAuthError(Object? error) {
    final text = (error is Map ? error['message'] : error)?.toString().toLowerCase() ?? '';
    return text.contains('auth') || text.contains('token') || text.contains('jwt') || text.contains('401');
  }

  void _deliver(String event, Object? data) {
    final controller = _events[event];
    if (controller != null && !controller.isClosed) controller.add(data);
  }

  void _closeSocket() {
    final socket = _socket;
    _socket = null;
    if (socket == null) return;
    socket.clearListeners();
    socket.dispose();
  }

  void _set(SocketStatus status) {
    if (_current == status) return;
    _current = status;
    if (!_status.isClosed) _status.add(status);
  }

  void _log(String message) => developer.log(message, name: 'socket');

  Future<void> dispose() async {
    await disconnect();
    await _status.close();
    for (final controller in _events.values) {
      await controller.close();
    }
    _events.clear();
  }
}
