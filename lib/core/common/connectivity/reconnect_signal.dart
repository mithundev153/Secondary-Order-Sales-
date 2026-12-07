import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:secondary_sales/core/common/lifecycle/app_return_listener.dart';

/// Ticks at the moments the server may have become reachable again: the phone's network comes
/// back, the app returns to the screen, and every [every] as a safety net (a network can be "up"
/// while the server is not).
///
/// Whoever waits on the server listens — e.g. an offline session that needs a real one.
class ReconnectSignal {
  ReconnectSignal(Connectivity connectivity, {Duration every = const Duration(minutes: 2)}) {
    _connectivitySub = connectivity.onConnectivityChanged.listen((results) {
      if (results.any((r) => r != ConnectivityResult.none)) _tick();
    });
    _returnListener = AppReturnListener(onReturn: _tick);
    _timer = Timer.periodic(every, (_) => _tick());
  }

  final _controller = StreamController<void>.broadcast();
  late final StreamSubscription<List<ConnectivityResult>> _connectivitySub;
  late final AppReturnListener _returnListener;
  late final Timer _timer;

  Stream<void> get stream => _controller.stream;

  void _tick() {
    if (!_controller.isClosed) _controller.add(null);
  }

  Future<void> dispose() async {
    _timer.cancel();
    _returnListener.dispose();
    await _connectivitySub.cancel();
    await _controller.close();
  }
}
