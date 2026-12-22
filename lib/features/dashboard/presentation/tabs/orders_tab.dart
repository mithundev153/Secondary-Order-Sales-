import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/sales_order/presentation/cubit/sales_orders_cubit.dart';
import 'package:gbserp/features/sales_order/presentation/pages/sales_orders_page.dart';
import 'package:gbserp/l10n/app_localizations.dart';

class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final orders = context.read<SalesOrdersCubit>();

    return SalesOrdersView(
      cubit: orders,
      padding: EdgeInsets.fromLTRB(
        UISpace.paddingM,
        MediaQuery.paddingOf(context).top + UISpace.space3,
        UISpace.paddingM,
        UISpace.space8,
      ),
      header: TabPageHeader(title: l.tabOrders),
    );
  }
}
