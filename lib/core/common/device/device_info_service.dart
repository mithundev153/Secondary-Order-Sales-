import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:secondary_sales/core/common/device/device_info_model.dart';
import 'package:package_info_plus/package_info_plus.dart';

class DeviceInfoService {
  DeviceInfoModel? _deviceInfo;

  /// Only valid once [init] has run, which app bootstrap does before any
  /// feature code is reachable.
  DeviceInfoModel get deviceInfo => _deviceInfo!;

  /// Null until [init] completes. For callers that must degrade rather than
  /// throw when device info is not ready yet, such as `DeviceHeaderInterceptor`.
  DeviceInfoModel? get deviceInfoOrNull => _deviceInfo;

  /// Channel onto `MainActivity`, which owns the platform lookups.
  static const _identityChannel =
      MethodChannel('com.genweb2.secondarysales/device_identity');

  static const _storage = FlutterSecureStorage();

  /// Key the fallback installation id is kept under. Secure storage rather
  /// than shared preferences so clearing the app cache does not silently
  /// rebind the handset.
  static const _installationIdKey = 'device_installation_id';

  /// A value that identifies this handset, not its firmware build.
  ///
  /// `androidInfo.id` used to fill this, which is `android.os.Build.ID`, the
  /// build every unit of a model shares. The server hashes the result into a
  /// unique fingerprint, so one model on one build could be bound by exactly
  /// one user, and a second handset of that model passed as the bound one.
  ///
  /// `MainActivity.deviceIdentity` answers with the hardware serial where the
  /// platform still parts with it, otherwise `Settings.Secure.ANDROID_ID`,
  /// which is unique per device and signing key, needs no permission, and
  /// survives a reinstall. Both are resolved in that one call.
  ///
  /// The stored id below covers the rare handset that reports neither. It is
  /// lost on uninstall, which costs that user a rebind.
  Future<String> _androidDeviceId() async {
    try {
      final value = await _identityChannel.invokeMethod<String>('deviceIdentity');
      if (value != null && value.isNotEmpty) {
        return value;
      }
    } on PlatformException {
      // The handset gave nothing up. Fall through to the stored id.
    } on MissingPluginException {
      // An older host without the channel. Same fallback.
    }
    return _installationId();
  }

  /// The stored fallback, generated once and reused from then on.
  Future<String> _installationId() async {
    try {
      final stored = await _storage.read(key: _installationIdKey);
      if (stored != null && stored.isNotEmpty) {
        return stored;
      }
    } catch (_) {
      // Unreadable keystore. Fall through and mint a fresh one.
    }
    final random = Random.secure();
    final minted =
        'inst-${base64UrlEncode(List<int>.generate(16, (_) => random.nextInt(256)))}';
    try {
      await _storage.write(key: _installationIdKey, value: minted);
    } catch (_) {
      // Not persisted, so the next launch mints another and rebinds. Better
      // than refusing to sign in.
    }
    return minted;
  }

  Future<void> init() async {
    final deviceInfoPlugin = DeviceInfoPlugin();
    final packageInfo = await PackageInfo.fromPlatform();

    String deviceId = 'unknown';
    String deviceName = 'unknown';
    String osType = Platform.operatingSystem;
    String osVersion = Platform.operatingSystemVersion;
    String manufacturer = 'unknown';
    String model = 'unknown';

    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfoPlugin.androidInfo;
        deviceId = await _androidDeviceId();
        deviceName = androidInfo.device;
        osVersion = androidInfo.version.release;
        manufacturer = androidInfo.manufacturer;
        model = androidInfo.model;
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfoPlugin.iosInfo;
        deviceId = iosInfo.identifierForVendor ?? 'unknown';
        deviceName = iosInfo.name;
        osVersion = iosInfo.systemVersion;
        manufacturer = 'Apple';
        model = iosInfo.model;
      }
    } catch (e) {
      // Fallback defaults on error
    }

    _deviceInfo = DeviceInfoModel(
      deviceId: deviceId,
      deviceName: deviceName,
      osType: osType,
      osVersion: osVersion,
      appVersion: packageInfo.version,
      manufacturer: manufacturer,
      model: model,
    );
  }
}
