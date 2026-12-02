import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:job_play/core/common/auth/auth_api.dart';
import 'package:job_play/core/common/auth/auth_session.dart';
import 'package:job_play/core/common/auth/auth_tokens.dart';
import 'package:job_play/core/common/auth/session_expiry_handler.dart';
import 'package:job_play/core/common/connectivity/connectivity_cubit.dart';
import 'package:job_play/core/common/device/device_info_service.dart';
import 'package:job_play/core/common/device/network_ip_service.dart';
import 'package:job_play/core/common/device/public_ip_service.dart';
import 'package:job_play/core/common/localization/locale_cubit.dart';
import 'package:job_play/core/local/hive_local_storage.dart';
import 'package:job_play/core/local/local_storage.dart';
import 'package:job_play/core/network/api_client.dart';
import 'package:job_play/core/network/device_header_interceptor.dart';
import 'package:job_play/core/network/environment.dart';
import 'package:job_play/core/network/network_status.dart';
import 'package:job_play/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:job_play/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:job_play/features/auth/domain/repositories/auth_repository.dart';
import 'package:job_play/features/auth/domain/usecases/get_signed_in_user_usecase.dart';
import 'package:job_play/features/auth/domain/usecases/logout_usecase.dart';
import 'package:job_play/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:job_play/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:job_play/features/auth/presentation/bloc/auth_event.dart';
// @generator:imports
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';

final sl = GetIt.instance;

/// Registers everything the app needs. Called once from `main`, after Hive has opened [box].
///
/// A new feature registers its datasource, repository, usecases and bloc/cubit at the end, the
/// way Auth does.
Future<void> init(Box box) async {
  /// Session
  sl.registerLazySingleton<TokenStore>(() => SecureTokenStoreImpl());
  sl.registerLazySingleton(() => AuthSession(sl()));

  /// Session expiry — the only path that clears tokens and returns to sign-in
  sl.registerLazySingleton<SessionExpiryHandler>(() => SessionExpiryHandler(tokenStore: sl()));

  /// Device Info
  sl.registerLazySingleton(() => DeviceInfoService());
  sl.registerLazySingleton(() => NetworkIpService(sl()));

  /// Public IP lookup — talks to a third-party echo host, so it gets a bare Dio of its own: no
  /// baseUrl, tight timeouts, and above all no interceptors, so the bearer token can never ride
  /// along to someone else's server.
  sl.registerLazySingleton<Dio>(
    () => Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
        responseType: ResponseType.plain,
      ),
    ),
    instanceName: 'publicIpDio',
  );
  sl.registerLazySingleton(() => PublicIpService(dio: sl<Dio>(instanceName: 'publicIpDio'), connectivity: sl()));

  /// Device Header Interceptor
  sl.registerLazySingleton<DeviceHeaderInterceptor>(
    () => DeviceHeaderInterceptor(deviceInfoService: sl(), networkIpService: sl(), publicIpService: sl()),
  );

  /// Network — Refresh Dio (no auth interceptors, only the device headers)
  sl.registerLazySingleton<Dio>(
    () => Dio(_baseOptions())..interceptors.add(sl<DeviceHeaderInterceptor>()),
    instanceName: 'refreshDio',
  );
  sl.registerLazySingleton<AuthApi>(() => AuthApi(sl<Dio>(instanceName: 'refreshDio')));

  /// Main Dio
  sl.registerLazySingleton<Dio>(() => Dio(_baseOptions()), instanceName: 'mainDio');

  /// ApiClient — every feature calls the API through this
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(
      dio: sl<Dio>(instanceName: 'mainDio'),
      tokenStore: sl<TokenStore>(),
      authApi: sl<AuthApi>(),
      mainDio: sl<Dio>(instanceName: 'mainDio'),
      deviceHeaderInterceptor: sl<DeviceHeaderInterceptor>(),
      onSessionExpired: () async {
        await sl<SessionExpiryHandler>().expire();
        sl<AuthBloc>().add(const AuthSessionExpired());
      },
    ),
  );

  /// LocalStorage
  sl.registerLazySingleton<LocalStorage>(() => HiveLocalStorage(box: box));

  /// Connectivity
  sl.registerLazySingleton(() => Connectivity());
  sl.registerLazySingleton(() => NetworkStatus(connectivity: sl()));
  sl.registerFactory(() => ConnectivityCubit(sl()));

  /// Language
  sl.registerLazySingleton(() => LocaleCubit());

  ///! Features - Auth
  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(apiClient: sl()));
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl(), localStorage: sl(), tokenStore: sl(), authSession: sl()),
  );
  sl.registerLazySingleton(() => SignInUseCase(sl()));
  sl.registerLazySingleton(() => GetSignedInUserUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => AuthBloc(signInUseCase: sl(), getSignedInUserUseCase: sl(), logoutUseCase: sl()));

  // @generator:di (tool/new_feature.dart registers new features above this line)
}

BaseOptions _baseOptions() => BaseOptions(
  baseUrl: EnvironmentConfig.baseUrl,
  connectTimeout: const Duration(seconds: 60),
  receiveTimeout: const Duration(seconds: 60),
  responseType: ResponseType.json,
  contentType: 'application/json',
);
