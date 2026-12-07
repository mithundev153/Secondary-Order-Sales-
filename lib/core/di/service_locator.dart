import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
// @generator:imports
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:secondary_sales/core/common/auth/auth_api.dart';
import 'package:secondary_sales/core/common/auth/auth_session.dart';
import 'package:secondary_sales/core/common/auth/auth_tokens.dart';
import 'package:secondary_sales/core/common/auth/session_expiry_handler.dart';
import 'package:secondary_sales/core/common/connectivity/connectivity_cubit.dart';
import 'package:secondary_sales/core/common/connectivity/reconnect_signal.dart';
import 'package:secondary_sales/core/common/device/device_info_service.dart';
import 'package:secondary_sales/core/common/device/network_ip_service.dart';
import 'package:secondary_sales/core/common/device/public_ip_service.dart';
import 'package:secondary_sales/core/common/localization/locale_cubit.dart';
import 'package:secondary_sales/core/local/hive_local_storage.dart';
import 'package:secondary_sales/core/local/local_storage.dart';
import 'package:secondary_sales/core/network/api_client.dart';
import 'package:secondary_sales/core/network/device_header_interceptor.dart';
import 'package:secondary_sales/core/network/environment.dart';
import 'package:secondary_sales/core/network/network_status.dart';
import 'package:secondary_sales/core/offline/cache/cache_store.dart';
import 'package:secondary_sales/core/offline/database/app_database.dart';
import 'package:secondary_sales/core/offline/offline_account.dart';
import 'package:secondary_sales/core/offline/offline_first.dart';
import 'package:secondary_sales/core/offline/sync/sync_cubit.dart';
import 'package:secondary_sales/core/offline/sync/sync_engine.dart';
import 'package:secondary_sales/core/offline/sync/sync_queue.dart';
import 'package:secondary_sales/core/offline/sync/sync_sender.dart';
import 'package:secondary_sales/core/socket/socket_client.dart';
import 'package:secondary_sales/core/socket/socket_cubit.dart';
import 'package:secondary_sales/core/socket/socket_session.dart';
import 'package:secondary_sales/features/auth/data/datasources/auth_offline_data_source.dart';
import 'package:secondary_sales/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:secondary_sales/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:secondary_sales/features/auth/domain/repositories/auth_repository.dart';
import 'package:secondary_sales/features/auth/domain/usecases/get_signed_in_user_usecase.dart';
import 'package:secondary_sales/features/auth/domain/usecases/logout_usecase.dart';
import 'package:secondary_sales/features/auth/domain/usecases/offline_session_usecase.dart';
import 'package:secondary_sales/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_event.dart';
import 'package:secondary_sales/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:secondary_sales/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:secondary_sales/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:secondary_sales/features/dashboard/domain/usecases/get_dashboard_summary_usecase.dart';
import 'package:secondary_sales/features/dashboard/presentation/cubit/dashboard_summary_cubit.dart';
import 'package:secondary_sales/features/leave/data/datasources/leave_remote_data_source.dart';
import 'package:secondary_sales/features/leave/data/repositories/leave_repository_impl.dart';
import 'package:secondary_sales/features/leave/domain/repositories/leave_repository.dart';
import 'package:secondary_sales/features/leave/domain/usecases/leave_usecases.dart';
import 'package:secondary_sales/features/leave/presentation/cubit/apply_leave_cubit.dart';
import 'package:secondary_sales/features/leave/presentation/cubit/leave_requests_cubit.dart';
import 'package:secondary_sales/features/secondary_order/data/repositories/secondary_order_repository_mock.dart';
import 'package:secondary_sales/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:secondary_sales/features/secondary_order/domain/repositories/secondary_order_repository.dart';
import 'package:secondary_sales/features/secondary_order/presentation/cubit/outlets_cubit.dart';
import 'package:secondary_sales/features/secondary_order/presentation/cubit/secondary_order_detail_cubit.dart';
import 'package:secondary_sales/features/secondary_order/presentation/cubit/secondary_orders_cubit.dart';
import 'package:secondary_sales/features/secondary_order/presentation/cubit/so_cart_cubit.dart';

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
  sl.registerLazySingleton(
    () => PublicIpService(
      dio: sl<Dio>(instanceName: 'publicIpDio'),
      connectivity: sl(),
    ),
  );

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
  sl.registerLazySingleton(() => ReconnectSignal(sl()), dispose: (signal) => signal.dispose());

  /// Offline — the phone's database, the outbox and its sync engine (see OFFLINE.md)
  sl.registerLazySingleton<AppDatabase>(AppDatabase.new, dispose: (db) => db.close());
  sl.registerLazySingleton(() => CacheStore(sl()));
  sl.registerLazySingleton(() => SyncQueue(sl()));
  sl.registerLazySingleton(() => SyncSender(sl()));
  sl.registerLazySingleton(
    () => SyncEngine(queue: sl(), sender: sl(), networkStatus: sl(), connectivity: sl(), authSession: sl()),
    dispose: (engine) => engine.dispose(),
  );
  sl.registerLazySingleton(
    () => OfflineFirst(cache: sl(), queue: sl(), engine: sl(), networkStatus: sl(), authSession: sl()),
  );
  sl.registerLazySingleton(() => OfflineAccount(database: sl(), engine: sl(), localStorage: sl()));
  sl.registerLazySingleton(() => SyncCubit(queue: sl(), engine: sl()));

  /// Socket — one Socket.IO connection, up while a real session is open (see SOCKET.md)
  sl.registerLazySingleton(
    () => SocketClient(
      url: EnvironmentConfig.socketUrl,
      path: EnvironmentConfig.socketPath,
      token: sl<ApiClient>().accessToken,
    ),
    dispose: (client) => client.dispose(),
  );
  sl.registerLazySingleton(() => SocketSession(client: sl(), reconnects: sl<ReconnectSignal>().stream));
  sl.registerLazySingleton(() => SocketCubit(sl()));

  /// Language
  sl.registerLazySingleton(() => LocaleCubit());

  ///! Features - Auth
  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(apiClient: sl()));
  sl.registerLazySingleton<AuthOfflineDataSource>(() => AuthOfflineDataSourceImpl());
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localStorage: sl(),
      tokenStore: sl(),
      authSession: sl(),
      offlineAccount: sl(),
      offlineDataSource: sl(),
    ),
  );
  sl.registerLazySingleton(() => SignInUseCase(sl()));
  sl.registerLazySingleton(() => GetSignedInUserUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => OfflineSessionUseCase(sl()));
  sl.registerLazySingleton(
    () => AuthBloc(
      signInUseCase: sl(),
      getSignedInUserUseCase: sl(),
      logoutUseCase: sl(),
      offlineSessionUseCase: sl(),
      reconnects: sl<ReconnectSignal>().stream,
    ),
  );

  ///! Features - Dashboard (its summary reads offline-first: the example to copy)
  sl.registerLazySingleton<DashboardRemoteDataSource>(() => DashboardRemoteDataSourceImpl(apiClient: sl()));
  sl.registerLazySingleton<DashboardRepository>(() => DashboardRepositoryImpl(remoteDataSource: sl(), offline: sl()));
  sl.registerLazySingleton(() => GetDashboardSummaryUseCase(sl()));
  sl.registerFactory(() => DashboardSummaryCubit(sl()));

  ///! Features - Leave (apply works offline: it goes through the outbox)
  sl.registerLazySingleton<LeaveRemoteDataSource>(() => LeaveRemoteDataSourceImpl(apiClient: sl()));
  sl.registerLazySingleton<LeaveRepository>(() => LeaveRepositoryImpl(remoteDataSource: sl(), offline: sl()));
  sl.registerLazySingleton(() => GetLeaveTypesUseCase(sl()));
  sl.registerLazySingleton(() => GetLeaveRequestsUseCase(sl()));
  sl.registerLazySingleton(() => ApplyLeaveUseCase(sl()));
  sl.registerLazySingleton(() => WatchQueuedLeavesUseCase(sl()));
  sl.registerFactory(() => ApplyLeaveCubit(getLeaveTypes: sl(), applyLeave: sl()));
  sl.registerFactory(() => LeaveRequestsCubit(getLeaveRequests: sl(), watchQueued: sl()));

  ///! Features - Secondary order (UI on sample data for now)
  // TODO(api): SecondaryOrderRepositoryImpl(remoteDataSource: sl(), offline: sl()) once the API is wired.
  sl.registerLazySingleton<SecondaryOrderRepository>(() => SecondaryOrderRepositoryMock(networkStatus: sl()));
  sl.registerFactory(() => OutletsCubit(sl()));
  sl.registerFactoryParam<SoCartCubit, Outlet, void>((outlet, _) => SoCartCubit(sl(), outlet: outlet));
  sl.registerFactory(() => SecondaryOrdersCubit(sl()));
  sl.registerFactory(() => SecondaryOrderDetailCubit(sl()));

  // @generator:di (tool/new_feature.dart registers new features above this line)
}

BaseOptions _baseOptions() => BaseOptions(
  baseUrl: EnvironmentConfig.baseUrl,
  connectTimeout: const Duration(seconds: 60),
  receiveTimeout: const Duration(seconds: 60),
  responseType: ResponseType.json,
  contentType: 'application/json',
);
