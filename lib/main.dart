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

const _environment = String.fromEnvironment('ENV', defaultValue: 'development');

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);
  _catchErrors();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  EnvironmentConfig.init(
    Environment.values.firstWhere((env) => env.name == _environment, orElse: () => Environment.development),
  );

  await Hive.initFlutter();
  final box = await Hive.openBox('app_box');
  await di.init(box);
  await di.sl<DeviceInfoService>().init();
  await di.sl<NetworkIpService>().init();
  unawaited(di.sl<PublicIpService>().init());
  unawaited(di.sl<SyncEngine>().start());
  di.sl<SocketSession>().bind(di.sl<AuthBloc>().stream.map((state) => state is Authenticated && !state.offline));
  runApp(const App());
}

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
