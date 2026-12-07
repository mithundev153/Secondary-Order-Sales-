import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:primary_order/core/common/connectivity/connectivity_cubit.dart';
import 'package:primary_order/core/common/connectivity/connectivity_state.dart';
import 'package:primary_order/core/common/localization/locale_cubit.dart';
import 'package:primary_order/core/network/environment.dart';
import 'package:primary_order/core/offline/sync/sync_cubit.dart';
import 'package:primary_order/core/presentation/smart/smart.dart';
import 'package:primary_order/core/routes/app_routes.dart';
import 'package:primary_order/core/socket/socket_client.dart';
import 'package:primary_order/core/socket/socket_cubit.dart';
import 'package:primary_order/core/theme/app_colors.dart';
import 'package:primary_order/core/utils/ui_spacing.dart';
import 'package:primary_order/features/auth/domain/entities/auth_user.dart';
import 'package:primary_order/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:primary_order/features/auth/presentation/bloc/auth_state.dart';
import 'package:primary_order/features/dashboard/presentation/cubit/dashboard_tab_cubit.dart';
import 'package:primary_order/features/dashboard/presentation/dashboard_actions.dart';
import 'package:primary_order/features/primary_order/domain/entities/primary_order_entities.dart';
import 'package:primary_order/features/primary_order/presentation/cubit/primary_orders_cubit.dart';
import 'package:primary_order/l10n/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Tab 3 — Profile: who is signed in, their orders in three numbers (a tap opens Orders
/// filtered), account details, settings (language, sync, leave, live connection), the app version,
/// and log out.
class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  late final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();

  void _switchLanguage() {
    final locale = context.read<LocaleCubit>();
    locale.changeLanguage(locale.state.languageCode == 'en' ? 'bn' : 'en');
  }

  void _showOrders([PrimaryOrderStatus? status]) =>
      DashboardActions.showOrders(context.read<DashboardTabCubit>(), context.read<PrimaryOrdersCubit>(), status);

  void _logout() => DashboardActions.confirmLogout(
    context,
    auth: context.read<AuthBloc>(),
    sync: context.read<SyncCubit>().state,
  );

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! Authenticated) return const SizedBox.shrink();

    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final user = auth.user;
    final offline = context.watch<ConnectivityCubit>().state is ConnectivityOffline || auth.offline;
    final orders = context.watch<PrimaryOrdersCubit>().state.orders;
    final sync = context.watch<SyncCubit>().state;
    final socket = context.watch<SocketCubit>().state;
    final english = context.watch<LocaleCubit>().state.languageCode == 'en';

    int count(PrimaryOrderStatus status) => orders.where((o) => o.status == status).length;

    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: UISpace.space6, bottom: UISpace.space3),
      child: Text(title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault)),
    );

    final (socketText, socketTone) = switch (socket) {
      SocketStatus.connected => (l.socketConnected, SmartTone.success),
      SocketStatus.connecting => (l.socketConnecting, SmartTone.info),
      SocketStatus.reconnecting => (l.socketReconnecting, SmartTone.warning),
      SocketStatus.unauthorized => (l.socketUnauthorized, SmartTone.danger),
      SocketStatus.off => (l.socketOff, SmartTone.neutral),
    };

    return ListView(
      padding: EdgeInsets.fromLTRB(
        UISpace.paddingM,
        MediaQuery.paddingOf(context).top + UISpace.space4,
        UISpace.paddingM,
        UISpace.space8,
      ),
      children: [
        _ProfileHeader(user: user, offline: offline),
        const SizedBox(height: UISpace.space4),

        // My orders in three numbers; a tap opens Orders filtered.
        Row(
          children: [
            Expanded(
              child: _Number(
                value: '${orders.length}',
                label: l.profileOrdersPlaced,
                tone: SmartTone.brand,
                onTap: _showOrders,
              ),
            ),
            const SizedBox(width: UISpace.space3),
            Expanded(
              child: _Number(
                value: '${count(PrimaryOrderStatus.pendingApproval)}',
                label: l.poStatusPending,
                tone: SmartTone.warning,
                onTap: () => _showOrders(PrimaryOrderStatus.pendingApproval),
              ),
            ),
            const SizedBox(width: UISpace.space3),
            Expanded(
              child: _Number(
                value: '${count(PrimaryOrderStatus.received)}',
                label: l.poStatusReceived,
                tone: SmartTone.success,
                onTap: () => _showOrders(PrimaryOrderStatus.received),
              ),
            ),
          ],
        ),

        section(l.profileAccountTitle),
        SmartCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              if (user.login.isNotEmpty)
                SmartListTile(
                  icon: Icons.alternate_email_rounded,
                  title: l.dashboardAccountLogin,
                  subtitle: user.login,
                  divider: true,
                ),
              SmartListTile(
                icon: Icons.phone_iphone_rounded,
                tone: SmartTone.success,
                title: l.dashboardAccountPhone,
                subtitle: user.phone.isEmpty ? '—' : user.phone,
                divider: true,
              ),
              SmartListTile(
                icon: Icons.badge_outlined,
                tone: SmartTone.info,
                title: l.dashboardAccountRole,
                subtitle: user.roleLabel,
                divider: true,
              ),
              SmartListTile(
                icon: Icons.tag_rounded,
                tone: SmartTone.neutral,
                title: l.profileUserId,
                subtitle: '#${user.id}',
              ),
            ],
          ),
        ),

        section(l.drawerSettings),
        SmartCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              SmartListTile(
                icon: Icons.translate_rounded,
                tone: SmartTone.info,
                title: l.quickLanguage,
                subtitle: english ? 'English' : 'বাংলা',
                trailing: SmartStatusChip(label: l.switchLanguage, tone: SmartTone.info),
                onTap: _switchLanguage,
                divider: true,
              ),
              SmartListTile(
                icon: Icons.cloud_sync_outlined,
                tone: sync.failed > 0
                    ? SmartTone.danger
                    : sync.pending > 0
                    ? SmartTone.warning
                    : SmartTone.success,
                title: l.syncTitle,
                subtitle: sync.failed > 0
                    ? l.syncHintFailed(sync.failed)
                    : sync.pending > 0
                    ? l.syncHintPending(sync.pending)
                    : l.syncHintClear,
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.syncCenter),
                divider: true,
              ),
              SmartListTile(
                icon: Icons.event_available_rounded,
                tone: SmartTone.brand,
                title: l.leaveMyTitle,
                subtitle: l.leaveApplyTitle,
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.leaveRequests),
                divider: !EnvironmentConfig.isProd,
              ),
              if (!EnvironmentConfig.isProd)
                SmartListTile(
                  icon: Icons.bolt_rounded,
                  tone: socketTone,
                  title: l.socketTitle,
                  subtitle: socketText,
                  status: SmartStatusChip(label: socketText, tone: socketTone),
                  onTap: () => context.read<SocketCubit>().retryNow(),
                ),
            ],
          ),
        ),

        section(l.profileAppTitle),
        SmartCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              FutureBuilder<PackageInfo>(
                future: _packageInfo,
                builder: (context, snapshot) => SmartListTile(
                  icon: Icons.info_outline_rounded,
                  tone: SmartTone.neutral,
                  title: l.profileVersion,
                  value: snapshot.data == null ? '' : '${snapshot.data!.version} (${snapshot.data!.buildNumber})',
                  divider: !EnvironmentConfig.isProd,
                ),
              ),
              if (!EnvironmentConfig.isProd) ...[
                SmartListTile(
                  icon: Icons.dns_outlined,
                  tone: SmartTone.warning,
                  title: l.profileServer,
                  subtitle: EnvironmentConfig.baseUrl,
                  value: EnvironmentConfig.environment.name,
                  divider: true,
                ),
                SmartListTile(
                  icon: Icons.view_in_ar_rounded,
                  tone: SmartTone.info,
                  title: l.uiKitTitle,
                  subtitle: l.uiKitHint,
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.uiKit),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: UISpace.space6),
        SmartButton.danger(label: l.logout, icon: Icons.logout_rounded, onPressed: _logout),
        const SizedBox(height: UISpace.space3),
        Text(
          l.logoutHint,
          textAlign: TextAlign.center,
          style: text.bodySmall?.copyWith(color: AppColors.fgMuted),
        ),
      ],
    );
  }
}

/// Avatar, name and role on the brand gradient, with an online / offline dot.
class _ProfileHeader extends StatelessWidget {
  final AuthUser user;
  final bool offline;

  const _ProfileHeader({required this.user, required this.offline});

  static const _radius = BorderRadius.all(Radius.circular(28));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final initials = user.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    return Smart3DBox(
      radius: _radius,
      depth: SmartDepth.high,
      lipColor: AppColors.brand800,
      shadowTint: AppColors.primary,
      child: ClipRRect(
        borderRadius: _radius,
        child: Stack(
          children: [
            const Positioned.fill(child: DashboardHeaderGradient()),
            Positioned(
              right: -36,
              top: -48,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1), width: 20),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(UISpace.space5),
              child: Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      DashboardAvatar(
                        initials: initials.isEmpty ? '?' : initials,
                        size: 72,
                        shape: DashboardAvatarShape.forRole(user.userRole),
                      ),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: offline ? AppColors.warning : AppColors.success,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: UISpace.space4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                        const SizedBox(height: UISpace.space1),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: UISpace.space2Half, vertical: UISpace.space0),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: UIRadius.pill,
                          ),
                          child: Text(
                            user.roleLabel,
                            style: text.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: UISpace.space1Half),
                        Text(
                          offline ? l.statusOffline : l.statusOnline,
                          style: text.labelSmall?.copyWith(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A raised count with its label; tappable.
class _Number extends StatelessWidget {
  final String value;
  final String label;
  final SmartTone tone;
  final VoidCallback onTap;

  const _Number({required this.value, required this.label, required this.tone, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SmartCard(
      depth: SmartDepth.low,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: tone.ink)),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.labelSmall?.copyWith(color: AppColors.fgMuted),
          ),
        ],
      ),
    );
  }
}
