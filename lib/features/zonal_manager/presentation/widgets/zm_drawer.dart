import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/routes/app_routes.dart';
import 'package:gbserp/features/auth/domain/entities/auth_user.dart';
import 'package:gbserp/features/dashboard/presentation/cubit/dashboard_sales_cubit.dart';
import 'package:gbserp/features/dashboard/presentation/cubit/dashboard_tab_cubit.dart';
import 'package:gbserp/features/dashboard/presentation/dashboard_actions.dart';
import 'package:gbserp/features/dashboard/presentation/widgets/drawer/side_menu.dart';
import 'package:gbserp/features/sales_order/presentation/cubit/sales_orders_cubit.dart';
import 'package:gbserp/features/zonal_manager/presentation/cubit/zm_approvals_cubit.dart';
import 'package:gbserp/features/zonal_manager/presentation/pages/my_team_page.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// The zonal manager's side menu: approvals (with what waits), the team, team orders and team
/// customers, on the shared [AppSideMenu]. No new order or customer request: a manager doesn't
/// take orders.
class ZmDrawer extends StatelessWidget {
  final AuthUser user;

  const ZmDrawer({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    // Read now: the menu's own context is gone once it has closed.
    final tabs = context.read<DashboardTabCubit>();
    final orders = context.read<SalesOrdersCubit>();
    final sales = context.read<DashboardSalesCubit>();
    final approvals = context.read<ZmApprovalsCubit>();
    final waiting = context.select<ZmApprovalsCubit, int>((c) => c.state.count);

    return AppSideMenu(
      user: user,
      items: [
        SideMenuSection(l.drawerSalesOrder),
        SideMenuItem(
          icon: Icons.fact_check_outlined,
          tone: SmartTone.warning,
          label: l.approvalsTitle,
          highlight: true,
          trailing: waiting > 0 ? SideMenuCount(waiting) : null,
          onTap: () => DashboardDrawer.closeThen(context, (page) async {
            await Navigator.of(page).pushNamed(AppRoutes.approvals);
            // Something may have been approved or sent back.
            approvals.load();
          }),
        ),
        SideMenuItem(
          icon: Icons.groups_rounded,
          tone: SmartTone.brand,
          label: l.teamTitle,
          onTap: () => DashboardDrawer.closeThen(
            context,
            (page) => Navigator.of(page).push(
              MaterialPageRoute<void>(
                builder: (_) => MyTeamPage(orders: sales.state.orders, waiting: approvals.state.orders),
              ),
            ),
          ),
        ),
        SideMenuItem(
          icon: Icons.receipt_long_rounded,
          tone: SmartTone.info,
          label: l.teamOrdersTitle,
          onTap: () => DashboardDrawer.closeThen(context, (_) => DashboardActions.showOrders(tabs, orders)),
        ),
        SideMenuItem(
          icon: Icons.groups_2_outlined,
          tone: SmartTone.success,
          label: l.teamCustomersTitle,
          onTap: () => DashboardDrawer.closeThen(context, (_) => tabs.show(DashboardTab.customers)),
        ),
      ],
    );
  }
}
