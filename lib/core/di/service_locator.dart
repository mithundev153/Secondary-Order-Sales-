import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:gbserp/core/common/auth/auth_api.dart';
import 'package:gbserp/core/common/auth/auth_session.dart';
import 'package:gbserp/core/common/auth/auth_tokens.dart';
import 'package:gbserp/core/common/auth/session_expiry_handler.dart';
import 'package:gbserp/core/common/connectivity/connectivity_cubit.dart';
import 'package:gbserp/core/common/connectivity/reconnect_signal.dart';
import 'package:gbserp/core/common/device/device_info_service.dart';
import 'package:gbserp/core/common/device/network_ip_service.dart';
import 'package:gbserp/core/common/device/public_ip_service.dart';
import 'package:gbserp/core/common/localization/locale_cubit.dart';
import 'package:gbserp/core/common/auth/user_scope.dart';
import 'package:gbserp/core/local/hive_local_storage.dart';
import 'package:gbserp/core/local/local_storage.dart';
import 'package:gbserp/core/network/api_client.dart';
import 'package:gbserp/core/network/device_header_interceptor.dart';
import 'package:gbserp/core/network/environment.dart';
import 'package:gbserp/core/network/network_status.dart';
import 'package:gbserp/core/odoo/odoo_client.dart';
import 'package:gbserp/core/offline/cache/cache_store.dart';
import 'package:gbserp/core/offline/database/app_database.dart';
import 'package:gbserp/core/offline/download/offline_download_cubit.dart';
import 'package:gbserp/core/offline/offline_account.dart';
import 'package:gbserp/core/offline/offline_first.dart';
import 'package:gbserp/core/offline/sync/sync_cubit.dart';
import 'package:gbserp/core/offline/sync/sync_engine.dart';
import 'package:gbserp/core/offline/sync/sync_queue.dart';
import 'package:gbserp/core/offline/sync/sync_sender.dart';
import 'package:gbserp/core/socket/socket_client.dart';
import 'package:gbserp/core/socket/socket_cubit.dart';
import 'package:gbserp/core/socket/socket_session.dart';
import 'package:gbserp/features/auth/data/datasources/auth_odoo_data_source.dart';
import 'package:gbserp/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:gbserp/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:gbserp/features/auth/domain/repositories/auth_repository.dart';
import 'package:gbserp/features/auth/domain/usecases/get_signed_in_user_usecase.dart';
import 'package:gbserp/features/auth/domain/usecases/logout_usecase.dart';
import 'package:gbserp/features/auth/domain/usecases/password_usecases.dart';
import 'package:gbserp/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:gbserp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:gbserp/features/auth/presentation/cubit/change_password_cubit.dart';
import 'package:gbserp/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:gbserp/features/auth/presentation/bloc/auth_event.dart';
import 'package:gbserp/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:gbserp/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:gbserp/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:gbserp/features/dashboard/domain/usecases/get_dashboard_summary_usecase.dart';
import 'package:gbserp/features/dashboard/presentation/cubit/dashboard_sales_cubit.dart';
import 'package:gbserp/features/profile/data/repositories/profile_repository_odoo.dart';
import 'package:gbserp/features/profile/domain/repositories/profile_repository.dart';
import 'package:gbserp/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:gbserp/features/dashboard/presentation/cubit/dashboard_summary_cubit.dart';
import 'package:gbserp/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:gbserp/features/notifications/domain/repositories/notification_repository.dart';
import 'package:gbserp/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:gbserp/features/customer_request/data/repositories/customer_request_repository_odoo.dart';
import 'package:gbserp/features/customer_request/domain/repositories/customer_request_repository.dart';
import 'package:gbserp/features/customer_request/presentation/cubit/customer_request_cubits.dart';
import 'package:gbserp/features/customers/presentation/cubit/customers_cubits.dart';
import 'package:gbserp/features/sales_order/data/datasources/order_draft_store.dart';
import 'package:gbserp/features/sales_order/data/repositories/sales_order_repository_odoo.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/domain/repositories/sales_order_repository.dart';
import 'package:gbserp/features/sales_order/presentation/cubit/sales_order_detail_cubit.dart';
import 'package:gbserp/features/sales_order/presentation/cubit/sales_order_form_cubit.dart';
import 'package:gbserp/features/sales_order/presentation/cubit/sales_orders_cubit.dart';
import 'package:gbserp/features/zonal_manager/presentation/cubit/zm_approvals_cubit.dart';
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
  // Whose orders the app lists (own, zone, division), set from the signed-in user's role.
  sl.registerLazySingleton(() => UserScope(sl()));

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
  // Sign-in is Odoo's own login (/web/session/authenticate): the user's Odoo login and password.
  // The API key (ODOO_API_KEY) is only for data: the user's phone, the reset email, later orders.
  // AuthRemoteDataSourceImpl (the app's /api/v1/auth API) stays for a backend that has it.
  sl.registerLazySingleton<OdooClient>(() => OdooClient(cache: sl(), networkStatus: sl()));
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthOdooDataSource(
      odoo: sl(),
      currentLogin: () async => (await sl<AuthRepository>().signedInUser())?.login,
    ),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localStorage: sl(),
      tokenStore: sl(),
      authSession: sl(),
      offlineAccount: sl(),
    ),
  );
  sl.registerLazySingleton(() => SignInUseCase(sl()));
  sl.registerLazySingleton(() => GetSignedInUserUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => RequestPasswordResetUseCase(sl()));
  sl.registerLazySingleton(() => ResetPasswordUseCase(sl()));
  sl.registerLazySingleton(() => ChangePasswordUseCase(sl()));
  sl.registerFactory(() => ForgotPasswordCubit(requestReset: sl(), reset: sl()));
  sl.registerFactory(() => ChangePasswordCubit(sl()));
  sl.registerLazySingleton(
    () => AuthBloc(signInUseCase: sl(), getSignedInUserUseCase: sl(), logoutUseCase: sl()),
  );

  ///! Features - Dashboard (its summary reads offline-first: the example to copy)
  sl.registerLazySingleton<DashboardRemoteDataSource>(() => DashboardRemoteDataSourceImpl(apiClient: sl()));
  sl.registerLazySingleton<DashboardRepository>(() => DashboardRepositoryImpl(remoteDataSource: sl(), offline: sl()));
  sl.registerLazySingleton(() => GetDashboardSummaryUseCase(sl()));
  sl.registerFactory(() => DashboardSummaryCubit(sl()));


  ///! Features - Sales order (UI on sample data for now)
  // Sales orders on Odoo (JSON-2) when the build has an API key (odoo.json), sample data otherwise.
  // Everything comes from the Odoo server; without its key (odoo.json) calls fail with a clear message.
  sl.registerLazySingleton<SalesOrderRepository>(
    () => SalesOrderRepositoryOdoo(
      client: sl(),
      currentUserId: () async => (await sl<AuthRepository>().signedInUser())?.id,
      currentUserName: () async => (await sl<AuthRepository>().signedInUser())?.name,
      queue: sl(),
      engine: sl(),
      networkStatus: sl(),
      cache: sl(),
      scope: sl(),
    ),
  );
  // Orders made offline are sent by the sync engine through the Odoo repository.
  sl<SyncSender>().register(
    SalesOrderRepositoryOdoo.syncEndpoint,
    (body, operationId) => (sl<SalesOrderRepository>() as SalesOrderRepositoryOdoo).pushQueued(body, operationId),
  );
  sl.registerFactoryParam<SalesOrderFormCubit, Customer?, void>(
    (customer, _) => SalesOrderFormCubit(
      sl(),
      customer: customer,
      drafts: OrderDraftStore(currentUserId: () async => (await sl<AuthRepository>().signedInUser())?.id),
    ),
  );
  sl.registerFactory(
    () => SalesOrdersCubit(
      sl(),
      pendingOrders: sl<SyncQueue>().watchEntity(SalesOrderRepositoryOdoo.syncEntity).map((tasks) => tasks.length),
    ),
  );
  sl.registerFactory(() => DashboardSalesCubit(sl()));
  sl.registerFactory(() => ZmApprovalsCubit(sl()));
  // My customers (with who hasn't ordered lately) and one customer's page.
  sl.registerFactory(() => CustomersCubit(sl()));
  sl.registerFactoryParam<CustomerProfileCubit, Customer, void>((customer, _) => CustomerProfileCubit(sl(), customer));

  // New-customer requests: archived res.partner records an admin approves; offline through the
  // sync queue.
  sl.registerLazySingleton<CustomerRequestRepository>(
    () => CustomerRequestRepositoryOdoo(
      client: sl(),
      currentUserId: () async => (await sl<AuthRepository>().signedInUser())?.id,
      currentUserName: () async => (await sl<AuthRepository>().signedInUser())?.name,
      queue: sl(),
      engine: sl(),
      networkStatus: sl(),
    ),
  );
  sl<SyncSender>().register(
    CustomerRequestRepositoryOdoo.syncEndpoint,
    (body, operationId) =>
        (sl<CustomerRequestRepository>() as CustomerRequestRepositoryOdoo).pushQueued(body, operationId),
  );
  sl.registerFactory(() => CustomerRequestFormCubit(sl()));
  sl.registerFactory(
    () => CustomerRequestsCubit(
      sl(),
      pendingOnPhone: sl<SyncQueue>().watchEntity(CustomerRequestRepositoryOdoo.syncEntity).map((t) => t.length),
    ),
  );

  // Profile: the signed-in user's Odoo record.
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryOdoo(
      client: sl(),
      currentUserId: () async => (await sl<AuthRepository>().signedInUser())?.id,
    ),
  );
  sl.registerFactory(() => ProfileCubit(sl()));

  // Offline data: everything the app needs without internet, brought onto the phone on the first
  // time online, every 12 hours, and on "Download now". Each read is kept by OdooClient.
  sl.registerLazySingleton(
    () => OfflineDownloadCubit(
      cache: sl(),
      networkStatus: sl(),
      steps: [
        OfflineStep('choices', () async => (await sl<SalesOrderRepository>().getOptions()).map((_) => null)),
        OfflineStep('customers', () => sl<SalesOrderRepository>().downloadCustomers()),
        OfflineStep('products', () => sl<SalesOrderRepository>().downloadProducts()),
        OfflineStep('orders', () async => (await sl<SalesOrderRepository>().getOrders()).map((page) => page.total)),
        // Dashboard and notifications: the same six months of orders.
        OfflineStep('dashboard', () async {
          final now = DateTime.now();
          final result = await sl<SalesOrderRepository>().getSalesSince(DateTime(now.year, now.month - 5));
          return result.map((orders) => orders.length);
        }),
        OfflineStep('profile', () async => (await sl<ProfileRepository>().load()).map((_) => null)),
      ],
    ),
  );
  sl.registerFactory(() => SalesOrderDetailCubit(sl()));

  ///! Features - Notifications (made from the sales orders for now)
  // Notifications from the user's Odoo orders; read marks kept on the phone per user.
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(
      salesOrders: sl(),
      currentUserId: () async => (await sl<AuthRepository>().signedInUser())?.id,
    ),
  );
  sl.registerFactory(() => NotificationsCubit(sl()));

  // @generator:di (tool/new_feature.dart registers new features above this line)
}

BaseOptions _baseOptions() => BaseOptions(
  baseUrl: EnvironmentConfig.baseUrl,
  connectTimeout: const Duration(seconds: 60),
  receiveTimeout: const Duration(seconds: 60),
  responseType: ResponseType.json,
  contentType: 'application/json',
);
