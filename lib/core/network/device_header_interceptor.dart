import 'package:dio/dio.dart';
import 'package:gbserp/core/common/device/device_info_service.dart';
import 'package:gbserp/core/common/device/network_ip_service.dart';
import 'package:gbserp/core/common/device/public_ip_service.dart';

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
    _set(options, kPublicIp, publicIpService.publicIp);

    handler.next(options);
  }

  void _set(RequestOptions options, String header, String? value) {
    if (value == null || value.isEmpty) {
      options.headers.remove(header);
    } else {
      options.headers[header] = value;
    }
  }
}
