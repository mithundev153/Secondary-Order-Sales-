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
import 'package:gbserp/features/zonal_manager/presentation/cubit/zm_approvals_cubit.dart';
import 'package:gbserp/features/zonal_manager/presentation/pages/my_team_page.dart';
import 'package:gbserp/features/zonal_manager/presentation/widgets/approvals_waiting_card.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// The zonal manager's Dashboard tab: what waits for their approval on top, then their team's
/// sales this month (the area's orders, [DashboardSalesCubit] in zone scope), today, the week /
/// six-month chart, the top salespeople (More opens [MyTeamPage]) and the top customers. Pull to
/// refresh reloads all of it.
class ZmHomeTab extends StatelessWidget {
  /// How far the figures card hangs below the blue header.
  static const double _cardOverlap = 58;

  const ZmHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! Authenticated) return const SizedBox.shrink();

    // Signed in on the phone only counts as offline too: nothing comes from the server yet.
    final offline = context.watch<ConnectivityCubit>().state is ConnectivityOffline;
    final ordersCubit = context.read<SalesOrdersCubit>();
    final l = AppLocalizations.of(context)!;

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
              context.read<ZmApprovalsCubit>().load(),
            ]),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: UISpace.space8),
              children: [
                // The blue runs behind all but the lower part of the figures card, so the card sits
                // over the header's foot.
                Stack(
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      bottom: _cardOverlap,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
                        child: Stack(
                          children: [
                            const Positioned.fill(child: DashboardHeaderGradient()),
                            // A soft ring on the right, clear of the bell.
                            Positioned(
                              right: -70,
                              top: top + 70,
                              child: Container(
                                width: 220,
                                height: 220,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.05), width: 26),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(UISpace.paddingM, top + UISpace.space3, UISpace.paddingM, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          HomeTopBar(
                            name: auth.user.name,
                            offline: offline,
                            onDark: true,
                            // The menu button opens the side menu; no avatar after the bell.
                            onMenuTap: () => Scaffold.of(context).openDrawer(),
                          ),
                          const SizedBox(height: UISpace.space5),
                          SalesMonthHero(stats: stats, loading: sales.loading, title: l.teamSalesInMonth),
                          const SizedBox(height: UISpace.space6),
                          SalesFigureCards(stats: stats),
                        ],
                      ),
                    ),
                  ],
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
                      // What waits for this manager's approval comes first.
                      const SizedBox(height: UISpace.space4),
                      const ApprovalsWaitingCard(),
                      const SizedBox(height: UISpace.space4),
                      SalesTodayCard(stats: stats),
                      const SizedBox(height: UISpace.space4),
                      SalesChartCard(week: stats.week, months: stats.months),
                      const SizedBox(height: UISpace.space4),
                      // Who in the team sold most this month; More opens the team page.
                      SalesTopCustomersCard(
                        customers: stats.salespeople,
                        all: stats.salespeople,
                        monthTotal: stats.monthTotal,
                        title: l.topSalespeopleTitle,
                        subtitle: l.teamActiveThisMonth(stats.salespeople.length),
                        icon: Icons.badge_outlined,
                        onMore: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => MyTeamPage(
                              orders: sales.orders,
                              waiting: context.read<ZmApprovalsCubit>().state.orders,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: UISpace.space4),
                      SalesTopCustomersCard(
                        customers: stats.topCustomers,
                        all: stats.allCustomers,
                        monthTotal: stats.monthTotal,
                      ),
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
