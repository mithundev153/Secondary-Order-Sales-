import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/common/connectivity/connectivity_cubit.dart';
import 'package:gbserp/core/common/connectivity/connectivity_state.dart';
import 'package:gbserp/core/offline/presentation/widgets/offline_download_banner.dart';
import 'package:gbserp/core/offline/presentation/widgets/offline_status_banner.dart';
import 'package:gbserp/core/offline/sync/sync_cubit.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:gbserp/features/auth/presentation/bloc/auth_state.dart';
import 'package:gbserp/features/dashboard/presentation/cubit/dashboard_sales_cubit.dart';
import 'package:gbserp/features/dashboard/presentation/widgets/home/home_top_bar.dart';
import 'package:gbserp/features/dashboard/presentation/widgets/home/sales_dashboard_widgets.dart';
import 'package:gbserp/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:gbserp/features/sales_order/presentation/cubit/sales_orders_cubit.dart';

/// Tab 1 — Dashboard: the greeting (the avatar opens the side menu), this month's sales, the last
/// seven days, this month's top customers, and the six-month trend — from the server's orders of
/// the last six months ([DashboardSalesCubit]). Pull to refresh syncs and reloads them; when the
/// Orders list reloads (a new order, back online) so does the dashboard.
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! Authenticated) return const SizedBox.shrink();

    // Signed in on the phone only counts as offline too: nothing comes from the server yet.
    final offline = context.watch<ConnectivityCubit>().state is ConnectivityOffline;
    final ordersCubit = context.read<SalesOrdersCubit>();

    return BlocListener<SalesOrdersCubit, SalesOrdersState>(
      // The Orders list finished reloading (saved order, refresh): the figures follow.
      listenWhen: (previous, current) =>
          previous.loading && !current.loading && current.failure == null && !current.hasFilters && current.search.isEmpty,
      listener: (context, _) {
        context.read<DashboardSalesCubit>().load();
        // A new or synced order, a status change: the bell follows.
        context.read<NotificationsCubit>().load();
      },
      child: BlocBuilder<DashboardSalesCubit, DashboardSalesState>(
      builder: (context, sales) {
        final stats = SalesDashboardStats(sales.orders);

        // The top bar (and the offline note) stay put; from the first card down, the page scrolls.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                UISpace.paddingM,
                MediaQuery.paddingOf(context).top + UISpace.space4,
                UISpace.paddingM,
                UISpace.space3,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Landing from the splash: the top bar, then each card, fade and rise in turn.
                  DashboardEntrance(
                    index: 0,
                    child: HomeTopBar(
                      name: auth.user.name,
                      offline: offline,
                      onAvatarTap: () => Scaffold.of(context).openDrawer(),
                    ),
                  ),
                  const OfflineStatusBanner(padding: EdgeInsets.only(top: UISpace.space4)),
                  // First time online (and every 12 hours): everything for offline, with progress.
                  const OfflineDownloadBanner(padding: EdgeInsets.only(top: UISpace.space3)),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => Future.wait([
                  context.read<SyncCubit>().syncNow(),
                  ordersCubit.load(),
                  context.read<DashboardSalesCubit>().load(),
                  context.read<NotificationsCubit>().load(),
                ]),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  // A little room on top, so the first card's shadow is not cut off.
                  padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space2, UISpace.paddingM, UISpace.space8),
                  children: [
                    DashboardEntrance(index: 1, child: SalesMonthHero(stats: stats, loading: sales.loading)),
                    const SizedBox(height: UISpace.space5),
                    DashboardEntrance(index: 2, child: SalesWeekCard(days: stats.week)),
                    const SizedBox(height: UISpace.space5),
                    DashboardEntrance(index: 3, child: SalesTopCustomersCard(customers: stats.topCustomers)),
                    const SizedBox(height: UISpace.space5),
                    DashboardEntrance(index: 4, child: SalesTrendCard(months: stats.months)),
                  ],
                ),
              ),
            ),
          ],
        );
      },
      ),
    );
  }
}
