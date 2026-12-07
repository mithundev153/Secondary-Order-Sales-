import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:primary_order/core/common/localization/language_drawer_action.dart';
import 'package:primary_order/core/network/environment.dart';
import 'package:primary_order/core/offline/sync/sync_cubit.dart';
import 'package:primary_order/core/presentation/smart/smart.dart';
import 'package:primary_order/core/routes/app_routes.dart';
import 'package:primary_order/core/socket/socket_client.dart';
import 'package:primary_order/core/socket/socket_cubit.dart';
import 'package:primary_order/core/utils/asset_icons.dart';
import 'package:primary_order/features/auth/domain/entities/auth_user.dart';
import 'package:primary_order/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:primary_order/features/dashboard/presentation/cubit/dashboard_tab_cubit.dart';
import 'package:primary_order/features/dashboard/presentation/dashboard_actions.dart';
import 'package:primary_order/features/primary_order/presentation/cubit/primary_orders_cubit.dart';
import 'package:primary_order/l10n/app_localizations.dart';

/// The main screen's side menu: who is signed in, Settings (sync, language), Developer (UI kit,
/// live connection — not in production), Primary order, and log out at the bottom.
class HomeDrawer extends StatelessWidget {
  final AuthUser user;

  const HomeDrawer({super.key, required this.user});

  static (String, DashboardTone) _socketLabel(AppLocalizations l, SocketStatus status) => switch (status) {
    SocketStatus.connected => (l.socketConnected, DashboardTone.success),
    SocketStatus.connecting => (l.socketConnecting, DashboardTone.info),
    SocketStatus.reconnecting => (l.socketReconnecting, DashboardTone.warning),
    SocketStatus.unauthorized => (l.socketUnauthorized, DashboardTone.danger),
    SocketStatus.off => (l.socketOff, DashboardTone.warning),
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final sync = context.watch<SyncCubit>().state;
    final (socketText, socketTone) = _socketLabel(l, context.watch<SocketCubit>().state);

    // Read now: the menu's own context is gone once it has closed.
    final orders = context.read<PrimaryOrdersCubit>();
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
        if (!EnvironmentConfig.isProd)
          DashboardDrawerSection(
            title: l.drawerDeveloper,
            actions: [
              DashboardDrawerAction(
                icon: AssetIcons.layers,
                tone: DashboardTone.info,
                label: l.uiKitTitle,
                subtitle: l.uiKitHint,
                onTap: () => DashboardDrawer.push(context, AppRoutes.uiKit),
              ),
              DashboardDrawerAction(
                icon: AssetIcons.bell,
                tone: socketTone,
                label: l.socketTitle,
                subtitle: socketText,
                // Tap: try to reconnect now.
                onTap: () => context.read<SocketCubit>().retryNow(),
              ),
            ],
          ),
        // Right above log out: primary order.
        DashboardDrawerSection(
          title: l.drawerPrimaryOrder,
          actions: [
            DashboardDrawerAction(
              icon: AssetIcons.shoppingCart,
              tone: DashboardTone.brand,
              label: l.poNewTitle,
              subtitle: l.poNewHint,
              onTap: () =>
                  DashboardDrawer.closeThen(context, (page) => DashboardActions.newOrder(Navigator.of(page), orders)),
            ),
            DashboardDrawerAction(
              icon: AssetIcons.receipt,
              tone: DashboardTone.info,
              label: l.poOrdersTitle,
              subtitle: l.poOrdersHint,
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
