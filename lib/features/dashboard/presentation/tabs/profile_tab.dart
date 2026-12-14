import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/common/connectivity/connectivity_cubit.dart';
import 'package:gbserp/core/common/connectivity/connectivity_state.dart';
import 'package:gbserp/core/common/localization/locale_cubit.dart';
import 'package:gbserp/core/offline/sync/sync_cubit.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/routes/app_routes.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/auth/domain/entities/auth_user.dart';
import 'package:gbserp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:gbserp/features/auth/presentation/bloc/auth_state.dart';
import 'package:gbserp/features/dashboard/presentation/dashboard_actions.dart';
import 'package:gbserp/features/profile/domain/entities/user_profile.dart';
import 'package:gbserp/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:gbserp/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:gbserp/l10n/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Tab 3 — Profile: who is signed in (fixed at the top), then — scrolling — their Odoo account
/// (photo, email, phones, role, company, team, functional and operating units; email and phones
/// editable), settings (language, password, sync), the app version, and log out. Pull to refresh
/// reloads the profile from the server.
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
    final offline = context.watch<ConnectivityCubit>().state is ConnectivityOffline;
    final sync = context.watch<SyncCubit>().state;
    final english = context.watch<LocaleCubit>().state.languageCode == 'en';
    final profileState = context.watch<ProfileCubit>().state;
    final profile = profileState.profile;
    String dash(String value) => value.trim().isEmpty ? '—' : value;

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
            children: [_ProfileHeader(user: user, profile: profile, offline: offline)],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<ProfileCubit>().load(),
            child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(UISpace.paddingM, 0, UISpace.paddingM, UISpace.space8),
            children: [
              section(l.profileAccountTitle),
              SmartCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    if (profile == null && profileState.failure != null)
                      SmartListTile(
                        icon: Icons.cloud_off_rounded,
                        tone: SmartTone.danger,
                        title: l.profileLoadFailed,
                        subtitle: l.profileTapToRetry,
                        onTap: () => context.read<ProfileCubit>().load(),
                        divider: true,
                      ),
                    if (user.login.isNotEmpty)
                      SmartListTile(
                        icon: Icons.alternate_email_rounded,
                        title: l.dashboardAccountLogin,
                        subtitle: profile?.login.isNotEmpty == true ? profile!.login : user.login,
                        divider: true,
                      ),
                    SmartListTile(
                      icon: Icons.email_outlined,
                      tone: SmartTone.info,
                      title: l.profileEmail,
                      subtitle: dash(profile?.email ?? ''),
                      divider: true,
                    ),
                    SmartListTile(
                      icon: Icons.phone_outlined,
                      tone: SmartTone.success,
                      title: l.dashboardAccountPhone,
                      subtitle: dash(profile?.phone ?? user.phone),
                      divider: true,
                    ),
                    if (profile?.hasMobile ?? true)
                      SmartListTile(
                        icon: Icons.phone_iphone_rounded,
                        tone: SmartTone.success,
                        title: l.profileMobile,
                        subtitle: dash(profile?.mobile ?? ''),
                        divider: true,
                      ),
                    SmartListTile(
                      icon: Icons.edit_outlined,
                      tone: SmartTone.brand,
                      title: l.profileEditTitle,
                      subtitle: l.profileEditHint,
                      onTap: profile == null ? null : () => EditProfilePage.open(context, context.read<ProfileCubit>()),
                    ),
                  ],
                ),
              ),

              section(l.profileWorkTitle),
              SmartCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SmartListTile(
                      icon: Icons.badge_outlined,
                      tone: SmartTone.info,
                      title: l.dashboardAccountRole,
                      subtitle: profile == null ? user.roleLabel : _roleLabel(l, profile.role),
                      divider: true,
                    ),
                    if (profile != null && profile.jobTitle.isNotEmpty)
                      SmartListTile(
                        icon: Icons.work_outline_rounded,
                        tone: SmartTone.info,
                        title: l.profileJobTitle,
                        subtitle: profile.jobTitle,
                        divider: true,
                      ),
                    SmartListTile(
                      icon: Icons.apartment_rounded,
                      tone: SmartTone.neutral,
                      title: l.profileCompany,
                      subtitle: dash(profile?.company ?? ''),
                      divider: true,
                    ),
                    SmartListTile(
                      icon: Icons.groups_2_outlined,
                      tone: SmartTone.warning,
                      title: l.profileSalesTeam,
                      subtitle: dash(profile?.salesTeam ?? ''),
                      divider: true,
                    ),
                    SmartListTile(
                      icon: Icons.category_outlined,
                      tone: SmartTone.brand,
                      title: l.profileFunctionalUnits,
                      subtitle: dash((profile?.functionalUnits ?? const []).join(', ')),
                      divider: true,
                    ),
                    SmartListTile(
                      icon: Icons.store_mall_directory_outlined,
                      tone: SmartTone.brand,
                      title: l.profileOperatingUnits,
                      subtitle: dash((profile?.operatingUnits ?? const []).join(', ')),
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
                      icon: Icons.lock_reset_rounded,
                      tone: SmartTone.brand,
                      title: l.passwordChangeTitle,
                      subtitle: l.passwordChangeHint,
                      onTap: () => Navigator.of(context).pushNamed(AppRoutes.changePassword),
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
                      ),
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
        ),
      ],
    );
  }

  static String _roleLabel(AppLocalizations l, ProfileRole role) => switch (role) {
    ProfileRole.salesperson => l.roleSalesperson,
    ProfileRole.teamLead => l.roleTeamLead,
    ProfileRole.salesManager => l.roleSalesManager,
    ProfileRole.zonalManager => l.roleZonalManager,
    ProfileRole.divisionalManager => l.roleDivisionalManager,
  };
}

/// Photo (or initials), name and role on the brand gradient, with an online / offline dot. The
/// Odoo profile's name, photo and role once loaded; the sign-in's until then.
class _ProfileHeader extends StatelessWidget {
  final AuthUser user;
  final UserProfile? profile;
  final bool offline;

  const _ProfileHeader({required this.user, required this.profile, required this.offline});

  static const _radius = BorderRadius.all(Radius.circular(28));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final name = profile?.name.isNotEmpty == true ? profile!.name : user.name;
    final role = profile == null ? user.roleLabel : _ProfileTabState._roleLabel(l, profile!.role);
    final shape = DashboardAvatarShape.forRole(user.userRole);
    final initials = name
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
                      if (profile?.photo case final photo?)
                        Container(
                          width: 72,
                          height: 72,
                          decoration: ShapeDecoration(
                            shape: shape.border(const BorderSide(color: Colors.white, width: 3)),
                            image: DecorationImage(image: MemoryImage(photo), fit: BoxFit.cover),
                          ),
                        )
                      else
                        DashboardAvatar(initials: initials.isEmpty ? '?' : initials, size: 72, shape: shape),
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
                          name,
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
                            role,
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
