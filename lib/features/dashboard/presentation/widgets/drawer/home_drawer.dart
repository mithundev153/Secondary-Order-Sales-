import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/common/localization/language_drawer_action.dart';
import 'package:secondary_sales/core/offline/sync/sync_cubit.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/routes/app_routes.dart';
import 'package:secondary_sales/core/utils/asset_icons.dart';
import 'package:secondary_sales/features/auth/domain/entities/auth_user.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:secondary_sales/features/dashboard/presentation/cubit/dashboard_tab_cubit.dart';
import 'package:secondary_sales/features/dashboard/presentation/dashboard_actions.dart';
import 'package:secondary_sales/features/secondary_order/presentation/cubit/secondary_orders_cubit.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// The main screen's side menu: who is signed in, Settings (sync, language), Developer (UI kit,
/// live connection — not in production), Secondary order, and log out at the bottom.
class HomeDrawer extends StatelessWidget {
  final AuthUser user;

  const HomeDrawer({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final sync = context.watch<SyncCubit>().state;

    // Read now: the menu's own context is gone once it has closed.
    final orders = context.read<SecondaryOrdersCubit>();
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
        // 'package:secondary_sales/core/network/environment.dart'.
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
        // Right above log out: secondary order.
        DashboardDrawerSection(
          title: l.drawerSecondaryOrder,
          actions: [
            DashboardDrawerAction(
              icon: AssetIcons.shoppingCart,
              tone: DashboardTone.brand,
              label: l.soNewTitle,
              subtitle: l.soNewHint,
              onTap: () =>
                  DashboardDrawer.closeThen(context, (page) => DashboardActions.newOrder(Navigator.of(page), orders)),
            ),
            DashboardDrawerAction(
              icon: AssetIcons.receipt,
              tone: DashboardTone.info,
              label: l.soOrdersTitle,
              subtitle: l.soOrdersHint,
              // The Orders tab is right here.
              onTap: () => DashboardDrawer.closeThen(context, (_) => DashboardActions.showOrders(tabs, orders)),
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
