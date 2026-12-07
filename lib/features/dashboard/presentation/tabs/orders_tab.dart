import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/dashboard/presentation/dashboard_actions.dart';
import 'package:secondary_sales/features/secondary_order/presentation/cubit/secondary_orders_cubit.dart';
import 'package:secondary_sales/features/secondary_order/presentation/pages/secondary_orders_page.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// Tab 2 — Orders: the title and count, the search with its status filter (bottom sheet), and
/// every order; a tap opens its details. The Secondary order button closes to its icon while the list
/// scrolls down and opens again on the way back up.
class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final orders = context.read<SecondaryOrdersCubit>();

    return ScrollCollapsingFab(
      icon: Icons.add_shopping_cart_rounded,
      label: l.soNewTitle,
      onPressed: () => DashboardActions.newOrder(Navigator.of(context), orders),
      child: SecondaryOrdersView(
        cubit: orders,
        padding: EdgeInsets.fromLTRB(
          UISpace.paddingM,
          MediaQuery.paddingOf(context).top + UISpace.space3,
          UISpace.paddingM,
          ScrollCollapsingFab.clearance,
        ),
        header: Padding(
          padding: const EdgeInsets.only(bottom: UISpace.space4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [TitleLarge(l.tabOrders)]),
        ),
      ),
    );
  }
}
