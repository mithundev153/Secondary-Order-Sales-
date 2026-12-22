class DeviceInfoModel {
  /// Identifies this handset, and nothing coarser.
  ///
  /// The server hashes it into the fingerprint that device binding turns on,
  /// so it must never be filled from a model or firmware level value such as
  /// `androidInfo.id`, which is `android.os.Build.ID` and is the same on every
  /// unit of a model. `DeviceInfoService` is the only place that decides it.
  final String deviceId;
  final String deviceName;
  final String osType;
  final String osVersion;
  final String appVersion;
  final String manufacturer;
  final String model;

  DeviceInfoModel({
    required this.deviceId,
    required this.deviceName,
    required this.osType,
    required this.osVersion,
    required this.appVersion,
    required this.manufacturer,
    required this.model,
  });

  Map<String, dynamic> toJson() {
    return {
      'device_id': deviceId,
      'device_name': deviceName,
      'os_type': osType,
      'os_version': osVersion,
      'app_version': appVersion,
      'manufacturer': manufacturer,
      'model': model,
    };
  }
}
