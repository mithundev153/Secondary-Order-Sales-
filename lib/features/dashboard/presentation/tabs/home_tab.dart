import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

        final top = MediaQuery.paddingOf(context).top;

        // The blue header runs edge to edge from under the status bar — greeting, bell, avatar
        // and this month's sales on the brand gradient — and scrolls away with the cards under it.
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: RefreshIndicator(
            color: AppColors.primary,
            edgeOffset: top,
            onRefresh: () => Future.wait([
              context.read<SyncCubit>().syncNow(),
              ordersCubit.load(),
              context.read<DashboardSalesCubit>().load(),
              context.read<NotificationsCubit>().load(),
            ]),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: UISpace.space8),
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
                  child: Stack(
                    children: [
                      const Positioned.fill(child: DashboardHeaderGradient(watermark: BrandWatermark.header())),
                      Padding(
                        padding: EdgeInsets.fromLTRB(UISpace.paddingM, top + UISpace.space3, UISpace.paddingM, UISpace.space6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            HomeTopBar(
                              name: auth.user.name,
                              offline: offline,
                              onDark: true,
                              onAvatarTap: () => Scaffold.of(context).openDrawer(),
                            ),
                            const SizedBox(height: UISpace.space5),
                            SalesMonthHero(stats: stats, loading: sales.loading, flat: true),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(UISpace.paddingM, 0, UISpace.paddingM, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const OfflineStatusBanner(padding: EdgeInsets.only(top: UISpace.space4)),
                      // First time online (and every 12 hours): everything for offline, with progress.
                      const OfflineDownloadBanner(padding: EdgeInsets.only(top: UISpace.space3)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(UISpace.paddingM, 0, UISpace.paddingM, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: UISpace.space5),
                      SalesFigureCards(stats: stats),
                      const SizedBox(height: UISpace.space5),
                      SalesWeekCard(days: stats.week),
                      const SizedBox(height: UISpace.space5),
                      SalesTopCustomersCard(customers: stats.topCustomers, monthTotal: stats.monthTotal),
                      const SizedBox(height: UISpace.space5),
                      SalesTrendCard(months: stats.months),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      ),
    );
  }
}

