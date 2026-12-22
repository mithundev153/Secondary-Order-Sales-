import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Which network an interface belongs to, derived from its platform name.
enum NetworkInterfaceKind { wifi, mobile, other }

/// Resolves the device's current WiFi and mobile-data IPv4 addresses so they can
/// travel on every request as `X-WiFi-IP` / `X-Mobile-IP`.
///
/// Interfaces are enumerated through `dart:io` rather than a platform plugin:
/// it needs no extra Android permission and, unlike the WiFi-only plugin APIs,
/// it also exposes the cellular interface. Both values are cached and refreshed
/// on every connectivity change, so `DeviceHeaderInterceptor` can read them
/// synchronously instead of putting a syscall in front of each request.
class NetworkIpService {
  NetworkIpService(this._connectivity);

  final Connectivity _connectivity;

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  String? _wifiIp;
  String? _mobileIp;
  String? _localIp;

  /// Null while the device is off that network — see [refresh].
  String? get wifiIp => _wifiIp;

  String? get mobileIp => _mobileIp;

  /// The private address on whichever interface is actually carrying traffic.
  /// Overlaps [wifiIp] or [mobileIp] in the ordinary case; it exists separately
  /// because it also covers the interfaces neither one names.
  String? get localIp => _localIp;

  /// Android names its WiFi interface `wlan*`, iOS `en*`. A hotspot's `ap*` is
  /// deliberately excluded: serving WiFi is not the same as being on it.
  static const _wifiPrefixes = {'wlan', 'en'};

  /// `rmnet*` (Qualcomm) and `ccmni*` (MediaTek) are the Android cellular
  /// interfaces; `pdp_ip*` is the iOS one.
  static const _mobilePrefixes = {'rmnet', 'ccmni', 'pdp_ip'};

  /// Android prefixes NAT64 clat interfaces with `v4-`, e.g. `v4-rmnet_data0`.
  static const _clatPrefix = 'v4-';

  Future<void> init() async {
    await refresh();

    /// Switching between WiFi and mobile data hands the device a different
    /// address, so a cached IP is only good until the next change.
    _subscription = _connectivity.onConnectivityChanged.listen((_) => refresh());
  }

  Future<void> refresh() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
        includeLinkLocal: false,
      );

      applyInterfaces(interfaces);
    } catch (_) {
      /// An unreadable interface list is not worth failing a request over — the
      /// headers are simply omitted until the next refresh succeeds.
      _wifiIp = null;
      _mobileIp = null;
      _localIp = null;
    }
  }

  /// Picks one address per kind out of [interfaces]. Separate from [refresh] so
  /// the selection can be exercised without a real device's interface list.
  void applyInterfaces(List<NetworkInterface> interfaces) {
    String? wifiIp;
    String? mobileIp;
    String? otherIp;

    for (final interface in interfaces) {
      final address = interface.addresses.firstOrNull?.address;
      if (address == null || address.isEmpty) continue;

      switch (kindOf(interface.name)) {
        case NetworkInterfaceKind.wifi:
          wifiIp ??= address;
        case NetworkInterfaceKind.mobile:
          mobileIp ??= address;
        case NetworkInterfaceKind.other:
          otherIp ??= address;
      }
    }

    _wifiIp = wifiIp;
    _mobileIp = mobileIp;

    /// Both transports can be up at once, and both platforms route over WiFi
    /// when it is available, so it wins here too. The last fallback catches what
    /// neither prefix names — a docked tablet's ethernet, or the emulator's
    /// `eth0` — so a dev build still reports something usable.
    _localIp = wifiIp ?? mobileIp ?? otherIp;
  }

  /// Classifies a platform interface name. Pure and public so the naming table —
  /// the part that varies by vendor and OS — is testable off-device.
  static NetworkInterfaceKind kindOf(String interfaceName) {
    final lower = interfaceName.toLowerCase();
    final name = lower.startsWith(_clatPrefix) ? lower.substring(_clatPrefix.length) : lower;

    if (_wifiPrefixes.any(name.startsWith)) return NetworkInterfaceKind.wifi;
    if (_mobilePrefixes.any(name.startsWith)) return NetworkInterfaceKind.mobile;

    return NetworkInterfaceKind.other;
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
