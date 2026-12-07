import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:primary_order/core/presentation/smart/smart.dart';
import 'package:primary_order/core/theme/app_colors.dart';
import 'package:primary_order/core/utils/ui_spacing.dart';
import 'package:primary_order/features/dashboard/presentation/dashboard_actions.dart';
import 'package:primary_order/features/primary_order/presentation/cubit/primary_orders_cubit.dart';
import 'package:primary_order/features/primary_order/presentation/pages/primary_orders_page.dart';
import 'package:primary_order/l10n/app_localizations.dart';

/// Tab 2 — Orders: the title and count, the search with its status filter (bottom sheet), and
/// every order; a tap opens its details. The New order button closes to its icon while the list
/// scrolls down and opens again on the way back up.
class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final orders = context.read<PrimaryOrdersCubit>();

    return ScrollCollapsingFab(
      icon: Icons.add_shopping_cart_rounded,
      label: l.poNewTitle,
      onPressed: () => DashboardActions.newOrder(Navigator.of(context), orders),
      child: PrimaryOrdersView(
        cubit: orders,
        padding: EdgeInsets.fromLTRB(
          UISpace.paddingM,
          MediaQuery.paddingOf(context).top + UISpace.space3,
          UISpace.paddingM,
          ScrollCollapsingFab.clearance,
        ),
        header: Padding(
          padding: const EdgeInsets.only(bottom: UISpace.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.tabOrders, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault)),
              BlocBuilder<PrimaryOrdersCubit, PrimaryOrdersState>(
                builder: (context, state) => Text(
                  l.poOrdersCount(state.orders.length),
                  style: text.bodySmall?.copyWith(color: AppColors.fgMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
