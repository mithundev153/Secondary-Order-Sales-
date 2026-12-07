import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:secondary_sales/app.dart';
import 'package:secondary_sales/core/common/device/device_info_service.dart';
import 'package:secondary_sales/core/common/device/network_ip_service.dart';
import 'package:secondary_sales/core/common/device/public_ip_service.dart';
import 'package:secondary_sales/core/di/service_locator.dart' as di;
import 'package:secondary_sales/core/network/environment.dart';
import 'package:secondary_sales/core/offline/sync/sync_engine.dart';
import 'package:secondary_sales/core/presentation/smart/app_error_view.dart';
import 'package:secondary_sales/core/socket/socket_session.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_state.dart';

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
