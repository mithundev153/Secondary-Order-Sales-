import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:gbserp/app.dart';
import 'package:gbserp/core/common/device/device_info_service.dart';
import 'package:gbserp/core/common/device/network_ip_service.dart';
import 'package:gbserp/core/common/device/public_ip_service.dart';
import 'package:gbserp/core/di/service_locator.dart' as di;
import 'package:gbserp/core/network/environment.dart';
import 'package:gbserp/core/offline/sync/sync_engine.dart';
import 'package:gbserp/core/presentation/smart/app_error_view.dart';
import 'package:gbserp/core/socket/socket_session.dart';
import 'package:gbserp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:gbserp/features/auth/presentation/bloc/auth_state.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Which server the app talks to. Switch it at build time:
/// `flutter run --dart-define=ENV=production` (production, uat, qa, development, local).
const _environment = String.fromEnvironment('ENV', defaultValue: 'development');

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  // The phone's own splash (the logo on brand blue) stays up while the app starts and the kept
  // session is read; SplashPage takes it down once it knows where to go. One splash, no second
  // screen after it.
  FlutterNativeSplash.preserve(widgetsBinding: binding);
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

  // Sends the changes made offline whenever the phone is online (see OFFLINE.md).
  unawaited(di.sl<SyncEngine>().start());

  // The live connection: up while a real (online) session is open, down otherwise (see SOCKET.md).
  di.sl<SocketSession>().bind(di.sl<AuthBloc>().stream.map((state) => state is Authenticated && !state.offline));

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
