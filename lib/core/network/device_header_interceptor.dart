import 'package:dio/dio.dart';
import 'package:secondary_sales/core/common/device/device_info_service.dart';
import 'package:secondary_sales/core/common/device/network_ip_service.dart';
import 'package:secondary_sales/core/common/device/public_ip_service.dart';

/// Stamps the device-identity headers the backend uses to bind an account to
/// the device it signed in from. Applied to every outgoing request, the token
/// refresh included — the refresh is exactly the call a stolen token would make
/// from another device.
class DeviceHeaderInterceptor extends Interceptor {
  DeviceHeaderInterceptor({
    required this.deviceInfoService,
    required this.networkIpService,
    required this.publicIpService,
  });

  final DeviceInfoService deviceInfoService;
  final NetworkIpService networkIpService;
  final PublicIpService publicIpService;

  static const kDeviceId = 'X-Device-ID';
  static const kAppVersion = 'X-App-Version';
  static const kWifiIp = 'X-WiFi-IP';
  static const kMobileIp = 'X-Mobile-IP';
  static const kLocalIp = 'X-Local-IP';
  static const kPublicIp = 'X-Public-IP';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final deviceInfo = deviceInfoService.deviceInfoOrNull;

    _set(options, kDeviceId, deviceInfo?.deviceId);
    _set(options, kAppVersion, deviceInfo?.appVersion);
    _set(options, kWifiIp, networkIpService.wifiIp);
    _set(options, kMobileIp, networkIpService.mobileIp);
    _set(options, kLocalIp, networkIpService.localIp);

    /// Absent for the first moments after launch and after every network change,
    /// while the lookup it depends on is still out. Never waited on.
    _set(options, kPublicIp, publicIpService.publicIp);

    handler.next(options);
  }

  /// Absent beats empty: an omitted `X-WiFi-IP` reads as "not on WiFi", while
  /// `''` reads as a malformed address. Removing rather than skipping also
  /// clears the value a retry carried over in its cloned headers.
  void _set(RequestOptions options, String header, String? value) {
    if (value == null || value.isEmpty) {
      options.headers.remove(header);
    } else {
      options.headers[header] = value;
    }
  }
}
