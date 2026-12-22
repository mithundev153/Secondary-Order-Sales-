import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/routes/app_routes.dart';
import 'package:gbserp/features/auth/domain/entities/auth_user.dart';
import 'package:gbserp/features/dashboard/presentation/cubit/dashboard_tab_cubit.dart';
import 'package:gbserp/features/dashboard/presentation/dashboard_actions.dart';
import 'package:gbserp/features/dashboard/presentation/widgets/drawer/side_menu.dart';
import 'package:gbserp/features/sales_order/presentation/cubit/sales_orders_cubit.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// The salesperson's side menu: new order, orders, customers, approvals and customer requests,
/// on the shared [AppSideMenu].
class HomeDrawer extends StatelessWidget {
  final AuthUser user;

  const HomeDrawer({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    // Read now: the menu's own context is gone once it has closed.
    final orders = context.read<SalesOrdersCubit>();
    final tabs = context.read<DashboardTabCubit>();

    return AppSideMenu(
      user: user,
      items: [
        SideMenuSection(l.drawerSalesOrder),
        SideMenuItem(
          icon: Icons.add_shopping_cart_rounded,
          tone: SmartTone.brand,
          label: l.salesNewTitle,
          highlight: true,
          onTap: () => DashboardDrawer.closeThen(context, (page) => DashboardActions.newOrder(Navigator.of(page), orders)),
        ),
        SideMenuItem(
          icon: Icons.receipt_long_rounded,
          tone: SmartTone.info,
          label: l.salesOrdersTitle,
          // The Orders tab is right here.
          onTap: () => DashboardDrawer.closeThen(context, (_) => DashboardActions.showOrders(tabs, orders)),
        ),
        SideMenuItem(
          icon: Icons.groups_2_outlined,
          tone: SmartTone.success,
          label: l.customersTitle,
          onTap: () => DashboardDrawer.closeThen(context, (_) => tabs.show(DashboardTab.customers)),
        ),
        SideMenuItem(
          icon: Icons.fact_check_outlined,
          tone: SmartTone.warning,
          label: l.approvalsTitle,
          onTap: () => DashboardDrawer.push(context, AppRoutes.approvals),
        ),
        SideMenuItem(
          icon: Icons.person_add_alt_1_outlined,
          tone: SmartTone.success,
          label: l.customerRequestsTitle,
          onTap: () => DashboardDrawer.push(context, AppRoutes.customerRequests),
        ),
      ],
    );
  }
}
