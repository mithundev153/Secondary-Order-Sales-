import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/common/connectivity/connectivity_cubit.dart';
import 'package:gbserp/core/common/connectivity/connectivity_state.dart';
import 'package:gbserp/core/di/service_locator.dart';
import 'package:gbserp/core/offline/sync/sync_cubit.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/routes/app_routes.dart';
import 'package:gbserp/core/routes/route_observer.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/asset_icons.dart';
import 'package:gbserp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:gbserp/features/auth/presentation/bloc/auth_state.dart';
import 'package:gbserp/features/customers/presentation/pages/my_customers_page.dart';
import 'package:gbserp/features/dashboard/presentation/cubit/dashboard_sales_cubit.dart';
import 'package:gbserp/features/dashboard/presentation/cubit/dashboard_tab_cubit.dart';
import 'package:gbserp/features/dashboard/presentation/tabs/profile_tab.dart';
import 'package:gbserp/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:gbserp/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:gbserp/features/role_home/presentation/widgets/role_scope_listener.dart';
import 'package:gbserp/features/sales_order/presentation/cubit/sales_orders_cubit.dart';
import 'package:gbserp/features/zonal_manager/presentation/cubit/zm_approvals_cubit.dart';
import 'package:gbserp/features/zonal_manager/presentation/tabs/zm_home_tab.dart';
import 'package:gbserp/features/zonal_manager/presentation/tabs/zm_orders_tab.dart';
import 'package:gbserp/features/zonal_manager/presentation/widgets/zm_drawer.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// The zonal manager's app after sign-in ([RoleHomePage] opens it): Dashboard, Team orders, Team
/// customers and Profile in the bottom bar (no New order button: a manager doesn't take orders),
/// and the manager's side menu. The lists hold the zone's orders and customers — the repository
/// filters by [UserScope], which [RoleHomePage] has set before this opens.
///
/// It provides what the tabs share: the zone's orders ([SalesOrdersCubit]), its six months of
/// sales ([DashboardSalesCubit]), what waits for this manager's approval ([ZmApprovalsCubit]),
/// the notifications, the Odoo profile and which tab is showing ([DashboardTabCubit]).
class ZmDashboardPage extends StatelessWidget {
  const ZmDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => DashboardTabCubit()),
        BlocProvider(create: (_) => sl<SalesOrdersCubit>()..load()),
        BlocProvider(create: (_) => sl<DashboardSalesCubit>()..load()),
        BlocProvider(create: (_) => sl<ZmApprovalsCubit>()..load()),
        BlocProvider(create: (_) => sl<NotificationsCubit>()..load()),
        BlocProvider(create: (_) => sl<ProfileCubit>()..load()),
      ],
      // The profile may say this user is no longer a manager: then the salesperson app opens.
      child: const RoleScopeListener(child: _ZmDashboardView()),
    );
  }
}

class _ZmDashboardView extends StatefulWidget {
  const _ZmDashboardView();

  @override
  State<_ZmDashboardView> createState() => _ZmDashboardViewState();
}

class _ZmDashboardViewState extends State<_ZmDashboardView> {

  /// Tabs built so far. The dashboard is built at once and the others a moment after it has
  /// landed (not on their first tap, which made that tap lag); once built, the IndexedStack keeps
  /// each alive (its scroll position, its search).
  final Set<int> _builtTabs = {0};

  Timer? _warmUp;

  @override
  void initState() {
    super.initState();
    _warmUp = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _builtTabs.addAll(List.generate(DashboardTab.values.length, (i) => i)));
    });
  }

  @override
  void dispose() {
    _warmUp?.cancel();
    super.dispose();
  }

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
        // Back online: fresh orders.
        BlocListener<ConnectivityCubit, ConnectivityState>(
          listenWhen: (previous, current) => previous is ConnectivityOffline && current is ConnectivityOnline,
          listener: (context, _) {
            context.read<SalesOrdersCubit>().load();
            context.read<DashboardSalesCubit>().load();
            context.read<NotificationsCubit>().load();
            context.read<ZmApprovalsCubit>().load();
          },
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
          final tabs = [
            const ZmHomeTab(),
            const ZmOrdersTab(),
            MyCustomersPage(embedded: true, title: l.teamCustomersTitle),
            const ProfileTab(),
          ];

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
                drawer: ZmDrawer(user: auth.user),
                body: IndexedStack(
                  index: current,
                  children: [
                    // Each tab paints on its own layer, so the bar's animation (and the other
                    // tabs) never make it repaint.
                    for (final (i, tab) in tabs.indexed)
                      _builtTabs.contains(i) || i == current ? RepaintBoundary(child: tab) : const SizedBox.shrink(),
                  ],
                ),
                // Dashboard · Team orders · Team customers · Profile; no round button.
                bottomNavigationBar: RepaintBoundary(
                  child: BlocBuilder<SyncCubit, SyncState>(
                  buildWhen: (a, b) => a.pending != b.pending || a.failed != b.failed,
                  builder: (context, sync) => DashboardBottomNav(
                    currentIndex: current,
                    onTap: _selectTab,
                    items: [
                      DashboardBottomNavItem(icon: AssetIcons.layoutDashboard, label: l.tabDashboard),
                      DashboardBottomNavItem(
                        icon: AssetIcons.receipt,
                        label: l.tabOrders,
                        badge: sync.pending + sync.failed,
                        badgeAlert: sync.failed > 0,
                      ),
                      DashboardBottomNavItem(icon: AssetIcons.users, label: l.tabCustomers),
                      DashboardBottomNavItem(icon: AssetIcons.user, label: l.tabProfile),
                    ],
                  ),
                ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
