import 'package:flutter/widgets.dart';

/// Calls [onReturn] when the app comes back to the screen after it was hidden: the user went to
/// another app or the home screen, or locked the phone.
///
/// [AppLifecycleListener.onResume] alone also fires when the app only lost focus and never left
/// the screen. On Android, pulling down the notification shade, a system dialog or a call banner
/// goes inactive → resumed, so refreshing data there calls the API each time the shade closes. This
/// stays quiet for those.
class AppReturnListener {
  AppReturnListener({required this.onReturn}) {
    _listener = AppLifecycleListener(
      onHide: () => _wasHidden = true,
      onResume: () {
        if (!_wasHidden) return;
        _wasHidden = false;
        onReturn();
      },
    );
  }

  final VoidCallback onReturn;

  late final AppLifecycleListener _listener;

  bool _wasHidden = false;

  void dispose() => _listener.dispose();
}
