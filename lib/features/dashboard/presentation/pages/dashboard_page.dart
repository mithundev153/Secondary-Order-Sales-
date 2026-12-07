import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/common/connectivity/connectivity_cubit.dart';
import 'package:secondary_sales/core/common/connectivity/connectivity_state.dart';
import 'package:secondary_sales/core/di/service_locator.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/routes/app_routes.dart';
import 'package:secondary_sales/core/routes/route_observer.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/asset_icons.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_state.dart';
import 'package:secondary_sales/features/dashboard/presentation/cubit/dashboard_tab_cubit.dart';
import 'package:secondary_sales/features/dashboard/presentation/tabs/home_tab.dart';
import 'package:secondary_sales/features/dashboard/presentation/tabs/orders_tab.dart';
import 'package:secondary_sales/features/dashboard/presentation/tabs/profile_tab.dart';
import 'package:secondary_sales/features/dashboard/presentation/widgets/drawer/home_drawer.dart';
import 'package:secondary_sales/features/secondary_order/presentation/cubit/secondary_orders_cubit.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// The main screen after sign-in: three tabs in the bottom bar — Dashboard, Orders, Profile — and
/// the side menu. Each tab is its own widget under `tabs/`; this page only holds them together.
///
/// It provides what the tabs share: the orders list ([SecondaryOrdersCubit], loaded once) and which
/// tab is showing ([DashboardTabCubit], so a tab or the side menu can switch it).
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => DashboardTabCubit()),
        BlocProvider(create: (_) => sl<SecondaryOrdersCubit>()..load()),
      ],
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatefulWidget {
  const _DashboardView();

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  static const _tabs = [HomeTab(), OrdersTab(), ProfileTab()];

  /// Tabs built so far. A tab is built on its first visit rather than all at start-up; once built,
  /// the IndexedStack keeps it alive (its scroll position, its search).
  final Set<int> _builtTabs = {0};

  bool _isExitDialogShowing = false;

  final _scaffoldKey = GlobalKey<ScaffoldState>();

  Future<void> _onExitRequested() async {
    if (_isExitDialogShowing || !mounted) return;
    _isExitDialogShowing = true;
    try {
      final shouldExit = await ExitConfirmationDialog.show(context);
      if (shouldExit == true) await SystemNavigator.pop();
    } finally {
      _isExitDialogShowing = false;
    }
  }

  void _showExitDialogNextFrame() {
    Future.microtask(() {
      if (!mounted) return;
      _onExitRequested();
    });
  }

  void _selectTab(int index) => context.read<DashboardTabCubit>().show(DashboardTab.values[index]);

  void _handleBackPress() {
    // Back closes the side menu first; the PopScope would otherwise swallow it.
    final scaffold = _scaffoldKey.currentState;
    if (scaffold != null && scaffold.isDrawerOpen) {
      scaffold.closeDrawer();
      return;
    }
    // On Orders or Profile, back goes to Dashboard; on Dashboard it asks to exit.
    final tabs = context.read<DashboardTabCubit>();
    if (tabs.state != DashboardTab.home) {
      tabs.show(DashboardTab.home);
      return;
    }
    _showExitDialogNextFrame();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return MultiBlocListener(
      listeners: [
        // The session ended (log out, or it expired): to sign-in, unless it is already showing.
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (_, current) => current is Unauthenticated,
          listener: (context, _) {
            if (!currentRouteObserver.isCurrent(AppRoutes.signIn)) {
              Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.signIn, (_) => false);
            }
          },
        ),
        // An offline sign-in just got its real session: fresh orders, and say so.
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              previous is Authenticated && previous.offline && current is Authenticated && !current.offline,
          listener: (context, _) {
            context.read<SecondaryOrdersCubit>().load();
            SmartToast.success(context, l.offlineSessionResumed);
          },
        ),
        // Back online: fresh orders.
        BlocListener<ConnectivityCubit, ConnectivityState>(
          listenWhen: (previous, current) => previous is ConnectivityOffline && current is ConnectivityOnline,
          listener: (context, _) => context.read<SecondaryOrdersCubit>().load(),
        ),
        // A tab opened from anywhere gets built.
        BlocListener<DashboardTabCubit, DashboardTab>(
          listener: (context, tab) => setState(() => _builtTabs.add(tab.index)),
        ),
      ],
      child: BlocBuilder<AuthBloc, AuthState>(
        buildWhen: (_, current) => current is Authenticated,
        builder: (context, auth) {
          if (auth is! Authenticated) return const Scaffold(body: Center(child: CircularProgressIndicator()));
          final current = context.watch<DashboardTabCubit>().state.index;

          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (didPop) return;
              _handleBackPress();
            },
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle.dark,
              child: Scaffold(
                key: _scaffoldKey,
                backgroundColor: AppColors.bg,
                drawer: HomeDrawer(user: auth.user),
                body: IndexedStack(
                  index: current,
                  children: [
                    for (final (i, tab) in _tabs.indexed)
                      _builtTabs.contains(i) || i == current ? tab : const SizedBox.shrink(),
                  ],
                ),
                bottomNavigationBar: DashboardBottomNav(
                  currentIndex: current,
                  onTap: _selectTab,
                  items: [
                    DashboardBottomNavItem(icon: AssetIcons.layoutDashboard, label: l.tabDashboard),
                    DashboardBottomNavItem(icon: AssetIcons.receipt, label: l.tabOrders),
                    DashboardBottomNavItem(icon: AssetIcons.user, label: l.tabProfile),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
