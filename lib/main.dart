import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:job_play/app.dart';
import 'package:job_play/core/common/device/device_info_service.dart';
import 'package:job_play/core/common/device/network_ip_service.dart';
import 'package:job_play/core/common/device/public_ip_service.dart';
import 'package:job_play/core/di/service_locator.dart' as di;
import 'package:job_play/core/network/environment.dart';
import 'package:job_play/core/presentation/smart/app_error_view.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Which server the app talks to. Switch it at build time:
/// `flutter run --dart-define=ENV=production` (production, uat, qa, development, local).
const _environment = String.fromEnvironment('ENV', defaultValue: 'development');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _catchErrors();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  EnvironmentConfig.init(
    Environment.values.firstWhere((env) => env.name == _environment, orElse: () => Environment.development),
  );

  await Hive.initFlutter();
  final box = await Hive.openBox('app_box');
  await di.init(box);

  // Device identity first: every request, sign-in included, carries it.
  await di.sl<DeviceInfoService>().init();
  await di.sl<NetworkIpService>().init();
  // The public IP lookup is never waited on; requests go out without it until it lands.
  unawaited(di.sl<PublicIpService>().init());

  runApp(const App());
}

/// Every uncaught error is logged instead of lost, and a widget that fails to build shows a calm
/// card in release builds rather than the red error screen. Plug a crash reporter in here
/// (Crashlytics, Sentry) when the app gets one.
void _catchErrors() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    developer.log('Flutter error', error: details.exception, stackTrace: details.stack, name: 'app');
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    developer.log('Uncaught error', error: error, stackTrace: stack, name: 'app');
    return true;
  };

  if (kReleaseMode) ErrorWidget.builder = (_) => const AppErrorView();
}
