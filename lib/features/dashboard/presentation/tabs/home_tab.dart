import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/common/connectivity/connectivity_cubit.dart';
import 'package:secondary_sales/core/common/connectivity/connectivity_state.dart';
import 'package:secondary_sales/core/offline/presentation/widgets/offline_status_banner.dart';
import 'package:secondary_sales/core/offline/sync/sync_cubit.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_state.dart';
import 'package:secondary_sales/features/dashboard/presentation/widgets/home/home_top_bar.dart';
import 'package:secondary_sales/features/dashboard/presentation/widgets/home/so_dashboard_widgets.dart';
import 'package:secondary_sales/features/secondary_order/presentation/cubit/secondary_orders_cubit.dart';
import 'package:secondary_sales/features/secondary_order/presentation/pages/secondary_orders_page.dart';

/// Tab 1 — Dashboard: the greeting (the avatar opens the side menu), this month's order value,
/// what needs attention, and the six-month trend. Pull to refresh syncs and reloads the orders.
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! Authenticated) return const SizedBox.shrink();

    // Signed in on the phone only counts as offline too: nothing comes from the server yet.
    final offline = context.watch<ConnectivityCubit>().state is ConnectivityOffline || auth.offline;
    final ordersCubit = context.read<SecondaryOrdersCubit>();

    return BlocBuilder<SecondaryOrdersCubit, SecondaryOrdersState>(
      builder: (context, orders) {
        final stats = SoDashboardStats(orders.orders);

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
                  HomeTopBar(
                    name: auth.user.name,
                    offline: offline,
                    onAvatarTap: () => Scaffold.of(context).openDrawer(),
                  ),
                  const OfflineStatusBanner(padding: EdgeInsets.only(top: UISpace.space4)),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => Future.wait([context.read<SyncCubit>().syncNow(), ordersCubit.load()]),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  // A little room on top, so the first card's shadow is not cut off.
                  padding: const EdgeInsets.fromLTRB(
                    UISpace.paddingM,
                    UISpace.space2,
                    UISpace.paddingM,
                    UISpace.space8,
                  ),
                  children: [
                    SoMonthHero(stats: stats, loading: orders.loading),
                    const SizedBox(height: UISpace.space5),
                    // Orders saved on the phone, due for delivery, or cancelled lately — a tap opens it.
                    SoAttentionCard(
                      orders: stats.attention,
                      onOpen: (order) => SecondaryOrdersView.openOrder(context, ordersCubit, order),
                    ),
                    const SizedBox(height: UISpace.space5),
                    SoTrendCard(months: stats.months),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
