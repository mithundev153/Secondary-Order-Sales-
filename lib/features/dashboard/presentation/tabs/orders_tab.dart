import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/sales_order/presentation/cubit/sales_orders_cubit.dart';
import 'package:gbserp/features/sales_order/presentation/pages/sales_orders_page.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// Tab 2 — Orders: the title and count, the search with its status filter (bottom sheet), and
/// every order; a tap opens its details. New sales order is the bottom bar's round button.
class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final orders = context.read<SalesOrdersCubit>();

    // New sales order is the round button in the bottom bar, from every tab.
    return SalesOrdersView(
      cubit: orders,
      padding: EdgeInsets.fromLTRB(
        UISpace.paddingM,
        MediaQuery.paddingOf(context).top + UISpace.space3,
        UISpace.paddingM,
        UISpace.space8,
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
    );
  }
}
