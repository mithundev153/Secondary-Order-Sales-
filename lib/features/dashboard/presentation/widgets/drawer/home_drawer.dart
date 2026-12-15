import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/common/localization/language_drawer_action.dart';
import 'package:gbserp/core/offline/sync/sync_cubit.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/routes/app_routes.dart';
import 'package:gbserp/core/utils/asset_icons.dart';
import 'package:gbserp/features/auth/domain/entities/auth_user.dart';
import 'package:gbserp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:gbserp/features/dashboard/presentation/cubit/dashboard_tab_cubit.dart';
import 'package:gbserp/features/dashboard/presentation/dashboard_actions.dart';
import 'package:gbserp/features/sales_order/presentation/cubit/sales_orders_cubit.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// The main screen's side menu: who is signed in, Settings (sync, language), Developer (UI kit,
/// UI kit — not in production), Sales order, and log out at the bottom.
class HomeDrawer extends StatelessWidget {
  final AuthUser user;

  const HomeDrawer({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final sync = context.watch<SyncCubit>().state;

    // Read now: the menu's own context is gone once it has closed.
    final orders = context.read<SalesOrdersCubit>();
    final tabs = context.read<DashboardTabCubit>();
    final auth = context.read<AuthBloc>();

    return DashboardDrawer(
      name: user.name,
      subtitle: user.roleLabel,
      avatarShape: DashboardAvatarShape.forRole(user.userRole),
      details: [
        if (user.login.isNotEmpty)
          DashboardDrawerDetail(icon: AssetIcons.mail, label: l.dashboardAccountLogin, value: user.login),
        if (user.phone.isNotEmpty)
          DashboardDrawerDetail(icon: AssetIcons.phone, label: l.dashboardAccountPhone, value: user.phone),
      ],
      sections: [
        DashboardDrawerSection(
          title: l.drawerSettings,
          actions: [
            DashboardDrawerAction(
              icon: AssetIcons.cloudUpload,
              tone: sync.failed > 0
                  ? DashboardTone.danger
                  : sync.pending > 0
                  ? DashboardTone.warning
                  : DashboardTone.success,
              label: l.syncTitle,
              subtitle: sync.failed > 0
                  ? l.syncHintFailed(sync.failed)
                  : sync.pending > 0
                  ? l.syncHintPending(sync.pending)
                  : l.syncHintClear,
              onTap: () => DashboardDrawer.push(context, AppRoutes.syncCenter),
            ),
            LanguageDrawerAction.of(context),
          ],
        ),
        // Smart UI kit — kept for later. To show it again, uncomment this and import
        // 'package:gbserp/core/network/environment.dart'.
        // if (!EnvironmentConfig.isProd)
        //   DashboardDrawerSection(
        //     title: l.drawerDeveloper,
        //     actions: [
        //       DashboardDrawerAction(
        //         icon: AssetIcons.layers,
        //         tone: DashboardTone.info,
        //         label: l.uiKitTitle,
        //         subtitle: l.uiKitHint,
        //         onTap: () => DashboardDrawer.push(context, AppRoutes.uiKit),
        //       ),
        //     ],
        //   ),
        // Right above log out: sales order.
        DashboardDrawerSection(
          title: l.drawerSalesOrder,
          actions: [
            DashboardDrawerAction(
              icon: AssetIcons.shoppingCart,
              tone: DashboardTone.brand,
              label: l.salesNewTitle,
              subtitle: l.salesNewHint,
              onTap: () =>
                  DashboardDrawer.closeThen(context, (page) => DashboardActions.newOrder(Navigator.of(page), orders)),
            ),
            DashboardDrawerAction(
              icon: AssetIcons.receipt,
              tone: DashboardTone.info,
              label: l.salesOrdersTitle,
              subtitle: l.salesOrdersHint,
              // The Orders tab is right here.
              onTap: () => DashboardDrawer.closeThen(context, (_) => DashboardActions.showOrders(tabs, orders)),
            ),
            DashboardDrawerAction(
              icon: AssetIcons.users,
              tone: DashboardTone.info,
              label: l.customersTitle,
              subtitle: l.customersDrawerHint,
              onTap: () => DashboardDrawer.push(context, AppRoutes.myCustomers),
            ),
            DashboardDrawerAction(
              icon: AssetIcons.clipboardCheck,
              tone: DashboardTone.warning,
              label: l.approvalsTitle,
              subtitle: l.approvalsDrawerHint,
              onTap: () => DashboardDrawer.push(context, AppRoutes.approvals),
            ),
            DashboardDrawerAction(
              icon: AssetIcons.addOutlet,
              tone: DashboardTone.success,
              label: l.customerRequestsTitle,
              subtitle: l.customerRequestsDrawerHint,
              onTap: () => DashboardDrawer.push(context, AppRoutes.customerRequests),
            ),
          ],
        ),
      ],
      footerAction: DashboardDrawerAction(
        icon: AssetIcons.logOut,
        tone: DashboardTone.danger,
        label: l.logout,
        subtitle: l.logoutHint,
        onTap: () => DashboardDrawer.closeThen(
          context,
          (page) => DashboardActions.confirmLogout(page, auth: auth, sync: sync),
        ),
      ),
    );
  }
}
