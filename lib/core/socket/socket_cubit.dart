import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/socket/socket_client.dart';

/// The live connection's status, for the UI (drawer → Developer → Live connection).
class SocketCubit extends Cubit<SocketStatus> {
  SocketCubit(this._client) : super(_client.status) {
    _sub = _client.statusStream.listen(emit);
  }

  final SocketClient _client;
  late final StreamSubscription<SocketStatus> _sub;

  void retryNow() => _client.retryNow();

  @override
  Future<void> close() async {
    await _sub.cancel();
    return super.close();
  }
}
