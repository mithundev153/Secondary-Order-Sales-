import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:primary_order/core/common/connectivity/connectivity_cubit.dart';
import 'package:primary_order/core/common/connectivity/connectivity_state.dart';
import 'package:primary_order/core/offline/presentation/widgets/offline_status_banner.dart';
import 'package:primary_order/core/offline/sync/sync_cubit.dart';
import 'package:primary_order/core/theme/app_colors.dart';
import 'package:primary_order/core/utils/ui_spacing.dart';
import 'package:primary_order/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:primary_order/features/auth/presentation/bloc/auth_state.dart';
import 'package:primary_order/features/dashboard/presentation/widgets/home/home_top_bar.dart';
import 'package:primary_order/features/dashboard/presentation/widgets/home/po_dashboard_widgets.dart';
import 'package:primary_order/features/primary_order/presentation/cubit/primary_orders_cubit.dart';
import 'package:primary_order/features/primary_order/presentation/pages/primary_orders_page.dart';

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
    final ordersCubit = context.read<PrimaryOrdersCubit>();

    return BlocBuilder<PrimaryOrdersCubit, PrimaryOrdersState>(
      builder: (context, orders) {
        final stats = PoDashboardStats(orders.orders);

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => Future.wait([context.read<SyncCubit>().syncNow(), ordersCubit.load()]),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              UISpace.paddingM,
              MediaQuery.paddingOf(context).top + UISpace.space4,
              UISpace.paddingM,
              UISpace.space8,
            ),
            children: [
              HomeTopBar(name: auth.user.name, offline: offline, onAvatarTap: () => Scaffold.of(context).openDrawer()),
              const SizedBox(height: UISpace.space5),
              const OfflineStatusBanner(padding: EdgeInsets.only(bottom: UISpace.space5)),
              PoMonthHero(stats: stats, loading: orders.loading),
              const SizedBox(height: UISpace.space5),
              // Approved orders to receive, recent rejections — a tap opens the order.
              PoAttentionCard(
                orders: stats.attention,
                onOpen: (order) => PrimaryOrdersView.openOrder(context, ordersCubit, order),
              ),
              const SizedBox(height: UISpace.space5),
              PoTrendCard(months: stats.months),
            ],
          ),
        );
      },
    );
  }
}
