import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/common/connectivity/connectivity_cubit.dart';
import 'package:secondary_sales/core/common/localization/locale_cubit.dart';
import 'package:secondary_sales/core/common/navigator_key.dart';
import 'package:secondary_sales/core/di/service_locator.dart';
import 'package:secondary_sales/core/offline/sync/sync_cubit.dart';
import 'package:secondary_sales/core/routes/app_pages.dart';
import 'package:secondary_sales/core/routes/app_routes.dart';
import 'package:secondary_sales/core/routes/route_observer.dart';
import 'package:secondary_sales/core/socket/socket_cubit.dart';
import 'package:secondary_sales/core/theme/app_theme.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// The app shell: the blocs every page shares (session, connectivity, language, sync, socket) above the
/// navigator, the theme for the chosen language, and the routes.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<AuthBloc>()),
        BlocProvider(create: (_) => sl<ConnectivityCubit>()),
        BlocProvider.value(value: sl<LocaleCubit>()),
        BlocProvider.value(value: sl<SyncCubit>()),
        BlocProvider.value(value: sl<SocketCubit>()),
      ],
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) => MaterialApp(
          title: 'Secondary Sales',
          debugShowCheckedModeBanner: false,
          navigatorKey: navigatorKey,
          navigatorObservers: [appRouteObserver, currentRouteObserver],
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          // Bangla reads best in its own font.
          theme: locale.languageCode == 'bn' ? AppTheme.banglaTheme : AppTheme.lightTheme,
          initialRoute: AppRoutes.splash,
          onGenerateRoute: AppPages.generateRoute,
        ),
      ),
    );
  }
}
