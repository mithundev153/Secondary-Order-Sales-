import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/dashboard/presentation/dashboard_actions.dart';
import 'package:gbserp/features/sales_order/presentation/cubit/sales_orders_cubit.dart';
import 'package:gbserp/features/sales_order/presentation/pages/sales_orders_page.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// Tab 2 — Orders: the title and count, the search with its status filter (bottom sheet), and
/// every order; a tap opens its details. The New sales order button closes to its icon while the list
/// scrolls down and opens again on the way back up.
class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final orders = context.read<SalesOrdersCubit>();

    return ScrollCollapsingFab(
      icon: Icons.add_shopping_cart_rounded,
      label: l.salesNewTitle,
      onPressed: () => DashboardActions.newOrder(Navigator.of(context), orders),
      child: SalesOrdersView(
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
              TitleLarge(l.tabOrders),
            ],
          ),
        ),
      ),
    );
  }
}
