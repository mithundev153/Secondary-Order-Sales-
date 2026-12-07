import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:secondary_sales/core/common/connectivity/connectivity_cubit.dart';
import 'package:secondary_sales/core/common/connectivity/connectivity_state.dart';
import 'package:secondary_sales/core/common/localization/locale_cubit.dart';
import 'package:secondary_sales/core/network/environment.dart';
import 'package:secondary_sales/core/offline/sync/sync_cubit.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/routes/app_routes.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/auth/domain/entities/auth_user.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_state.dart';
import 'package:secondary_sales/features/dashboard/presentation/dashboard_actions.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// Tab 3 — Profile: who is signed in (fixed at the top), then — scrolling — account details,
/// settings (language, sync, leave), the app version, and log out.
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

  void _logout() =>
      DashboardActions.confirmLogout(context, auth: context.read<AuthBloc>(), sync: context.read<SyncCubit>().state);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! Authenticated) return const SizedBox.shrink();

    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final user = auth.user;
    final offline = context.watch<ConnectivityCubit>().state is ConnectivityOffline || auth.offline;
    final sync = context.watch<SyncCubit>().state;
    final english = context.watch<LocaleCubit>().state.languageCode == 'en';

    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: UISpace.space6, bottom: UISpace.space3),
      child: Text(
        title,
        style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault),
      ),
    );

    // The header and the three numbers stay put; from Account down, the page scrolls.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            UISpace.paddingM,
            MediaQuery.paddingOf(context).top + UISpace.space4,
            UISpace.paddingM,
            UISpace.space2,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [_ProfileHeader(user: user, offline: offline)],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(UISpace.paddingM, 0, UISpace.paddingM, UISpace.space8),
            children: [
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
                      ),
                      // Smart UI kit — kept for later; uncomment to show it again.
                      // SmartListTile(
                      //   icon: Icons.view_in_ar_rounded,
                      //   tone: SmartTone.info,
                      //   title: l.uiKitTitle,
                      //   subtitle: l.uiKitHint,
                      //   onTap: () => Navigator.of(context).pushNamed(AppRoutes.uiKit),
                      // ),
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
          ),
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
