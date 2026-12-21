import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:url_launcher/url_launcher.dart';

/// Tab 4 — Profile, laid out like the Customers tab: the large title, a card with the photo (or
/// initials), name, role and online dot (tap to edit); then the Odoo account (email and phones,
/// tap to mail or call; edit), the work details, settings, and log out with the app version.
/// Everything scrolls; pull to refresh reloads the profile from the server.
class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  late final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();

  void _switchLanguage() {
    HapticFeedback.selectionClick();
    final locale = context.read<LocaleCubit>();
    locale.changeLanguage(locale.state.languageCode == 'en' ? 'bn' : 'en');
  }

  void _logout() =>
      DashboardActions.confirmLogout(context, auth: context.read<AuthBloc>(), sync: context.read<SyncCubit>().state);

  void _edit() {
    final cubit = context.read<ProfileCubit>();
    if (cubit.state.profile == null) return;
    EditProfilePage.open(context, cubit);
  }

  Future<void> _launch(String scheme, String value) async {
    final target = value.replaceAll(RegExp(r'\s+'), '');
    if (target.isEmpty) return;
    await launchUrl(Uri(scheme: scheme, path: target));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! Authenticated) return const SizedBox.shrink();

    final l = AppLocalizations.of(context)!;
    final user = auth.user;
    final offline = context.watch<ConnectivityCubit>().state is ConnectivityOffline;
    final sync = context.watch<SyncCubit>().state;
    final english = context.watch<LocaleCubit>().state.languageCode == 'en';
    final profileState = context.watch<ProfileCubit>().state;
    final profile = profileState.profile;
    String dash(String value) => value.trim().isEmpty ? '—' : value;

    final syncTone = sync.failed > 0
        ? SmartTone.danger
        : sync.pending > 0
        ? SmartTone.warning
        : SmartTone.success;
    final syncText = sync.failed > 0
        ? l.syncHintFailed(sync.failed)
        : sync.pending > 0
        ? l.syncHintPending(sync.pending)
        : l.syncHintClear;

    final email = profile?.email ?? '';
    final phone = profile?.phone ?? user.phone;
    final mobile = profile?.mobile ?? '';

    Widget enter(Widget child) => child;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context.read<ProfileCubit>().load(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          UISpace.paddingM,
          MediaQuery.paddingOf(context).top + UISpace.space3,
          UISpace.paddingM,
          UISpace.space8,
        ),
        children: [
          TabPageHeader(title: l.tabProfile),
          enter(_ProfileCard(user: user, profile: profile, offline: offline, onEdit: profile == null ? null : _edit)),

          if (profile == null && profileState.failure != null) ...[
            const SizedBox(height: UISpace.space4),
            enter(
              SoftCard(
                padding: EdgeInsets.zero,
                onTap: () => context.read<ProfileCubit>().load(),
                child: _Row(
                  icon: Icons.cloud_off_rounded,
                  tone: SmartTone.danger,
                  label: l.profileLoadFailed,
                  value: l.profileTapToRetry,
                  trailing: const Icon(Icons.refresh_rounded, color: AppColors.danger),
                ),
              ),
            ),
          ],

          SoftSectionLabel(l.profileAccountTitle),
          enter(
            SoftCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _Row(
                    icon: Icons.email_outlined,
                    tone: SmartTone.info,
                    label: l.profileEmail,
                    value: dash(email),
                    onTap: email.isEmpty ? null : () => _launch('mailto', email),
                    divider: true,
                  ),
                  _Row(
                    icon: Icons.phone_outlined,
                    tone: SmartTone.success,
                    label: l.dashboardAccountPhone,
                    value: dash(phone),
                    onTap: phone.trim().isEmpty ? null : () => _launch('tel', phone),
                    divider: true,
                  ),
                  if (profile?.hasMobile ?? true)
                    _Row(
                      icon: Icons.phone_iphone_rounded,
                      tone: SmartTone.success,
                      label: l.profileMobile,
                      value: dash(mobile),
                      onTap: mobile.trim().isEmpty ? null : () => _launch('tel', mobile),
                      divider: true,
                    ),
                  _Row(
                    icon: Icons.edit_outlined,
                    tone: SmartTone.brand,
                    label: l.profileEditTitle,
                    value: l.profileEditHint,
                    onTap: profile == null ? null : _edit,
                    chevron: true,
                  ),
                ],
              ),
            ),
          ),

          SoftSectionLabel(l.profileWorkTitle),
          enter(
            Column(
              children: [
                // Role and team side by side; the longer details full width under them.
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _Tile(
                          icon: Icons.badge_outlined,
                          tone: SmartTone.brand,
                          label: l.dashboardAccountRole,
                          value: profile == null ? user.roleLabel : _roleLabel(l, profile.role),
                        ),
                      ),
                      const SizedBox(width: UISpace.space3),
                      Expanded(
                        child: _Tile(
                          icon: Icons.groups_2_outlined,
                          tone: SmartTone.warning,
                          label: l.profileSalesTeam,
                          value: dash(profile?.salesTeam ?? ''),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: UISpace.space3),
                SoftCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      if (profile != null && profile.jobTitle.isNotEmpty)
                        _Row(
                          icon: Icons.work_outline_rounded,
                          tone: SmartTone.info,
                          label: l.profileJobTitle,
                          value: profile.jobTitle,
                          divider: true,
                        ),
                      _Row(
                        icon: Icons.apartment_rounded,
                        tone: SmartTone.neutral,
                        label: l.profileCompany,
                        value: dash(profile?.company ?? ''),
                        divider: true,
                      ),
                      _Row(
                        icon: Icons.category_outlined,
                        tone: SmartTone.brand,
                        label: l.profileFunctionalUnits,
                        value: dash((profile?.functionalUnits ?? const []).join(', ')),
                        divider: true,
                      ),
                      _Row(
                        icon: Icons.store_mall_directory_outlined,
                        tone: SmartTone.brand,
                        label: l.profileOperatingUnits,
                        value: dash((profile?.operatingUnits ?? const []).join(', ')),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SoftSectionLabel(l.drawerSettings),
          enter(
            SoftCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _Row(
                    icon: Icons.translate_rounded,
                    tone: SmartTone.info,
                    label: l.quickLanguage,
                    value: english ? 'English' : 'বাংলা',
                    trailing: _LanguageSwitch(english: english, onTap: _switchLanguage),
                    onTap: _switchLanguage,
                    divider: true,
                  ),
                  _Row(
                    icon: Icons.lock_reset_rounded,
                    tone: SmartTone.brand,
                    label: l.passwordChangeTitle,
                    value: l.passwordChangeHint,
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.changePassword),
                    chevron: true,
                    divider: true,
                  ),
                  _Row(
                    icon: Icons.cloud_sync_outlined,
                    tone: syncTone,
                    label: l.syncTitle,
                    value: syncText,
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.syncCenter),
                    chevron: true,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: UISpace.space5),
          enter(
            SoftCard(
              padding: EdgeInsets.zero,
              onTap: _logout,
              child: _Row(
                icon: Icons.logout_rounded,
                tone: SmartTone.danger,
                label: l.logout,
                value: l.logoutHint,
                strongLabel: true,
                chevron: true,
              ),
            ),
          ),
          const SizedBox(height: UISpace.space5),
          FutureBuilder<PackageInfo>(
            future: _packageInfo,
            builder: (context, snapshot) => Center(
              child: Caption(
                snapshot.data == null ? '' : '${snapshot.data!.appName} · ${l.profileVersion} ${snapshot.data!.version}',
                color: AppColors.fgFaint,
              ),
            ),
          ),
        ],
      ),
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

/// Who is signed in, as a customer row: initials (or photo) in a tinted ring with the online dot,
/// the name, the role and online / offline; a pencil to edit.
class _ProfileCard extends StatelessWidget {
  final AuthUser user;
  final UserProfile? profile;
  final bool offline;
  final VoidCallback? onEdit;

  const _ProfileCard({required this.user, required this.profile, required this.offline, this.onEdit});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final name = profile?.name.isNotEmpty == true ? profile!.name : user.name;
    final role = profile == null ? user.roleLabel : _ProfileTabState._roleLabel(l, profile!.role);
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();
    final photo = profile?.photo;
    const tone = SmartTone.brand;

    return SoftCard(
      onTap: onEdit,
      padding: const EdgeInsets.fromLTRB(UISpace.space3, UISpace.space3, UISpace.space2, UISpace.space3),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tone.soft,
                  shape: BoxShape.circle,
                  border: Border.all(color: tone.strong.withValues(alpha: 0.35), width: 2),
                  image: photo == null ? null : DecorationImage(image: MemoryImage(photo), fit: BoxFit.cover),
                ),
                child: photo != null
                    ? null
                    : Text(
                        initials.isEmpty ? '?' : initials,
                        style: text.titleMedium?.copyWith(color: tone.ink, fontWeight: FontWeight.w800),
                      ),
              ),
              Positioned(
                right: -4,
                bottom: -4,
                child: _PulseDot(color: offline ? AppColors.warning : AppColors.success),
              ),
            ],
          ),
          const SizedBox(width: UISpace.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 1),
                Caption(role, color: AppColors.fgMuted, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: UISpace.space1),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: offline ? AppColors.warning : AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: UISpace.space1Half),
                    Caption(
                      offline ? l.statusOffline : l.statusOnline,
                      color: offline ? AppColors.warning700 : AppColors.success700,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (onEdit != null)
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: tone.soft, borderRadius: BorderRadius.circular(11)),
              child: Icon(Icons.edit_outlined, size: 18, color: tone.strong),
            ),
          const SizedBox(width: UISpace.space1),
        ],
      ),
    );
  }
}

/// The online / offline dot on the avatar.
class _PulseDot extends StatelessWidget {
  final Color color;

  const _PulseDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
      ),
    );
  }
}

/// One line of a group: a tinted icon tile, a small muted label over the value, and a trailing
/// widget or chevron; tappable when [onTap] is given.
class _Row extends StatelessWidget {
  final IconData icon;
  final SmartTone tone;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool chevron;
  final bool divider;

  /// The label as the line's title (bold, in the tone) rather than a small caption: log out.
  final bool strongLabel;

  const _Row({
    required this.icon,
    required this.tone,
    required this.label,
    required this.value,
    this.onTap,
    this.trailing,
    this.chevron = false,
    this.divider = false,
    this.strongLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space4, vertical: UISpace.space3),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: tone.soft, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: tone.strong, size: 20),
          ),
          const SizedBox(width: UISpace.space3),
          Expanded(
            child: strongLabel
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: text.titleSmall?.copyWith(color: tone.strong, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Caption(value, color: AppColors.fgMuted),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Caption(label, color: AppColors.fgMuted),
                      const SizedBox(height: 2),
                      Text(
                        value,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
          ),
          if (trailing case final t?) ...[const SizedBox(width: UISpace.space2), t],
          if (chevron) ...[
            const SizedBox(width: UISpace.space2),
            Icon(Icons.chevron_right_rounded, color: strongLabel ? tone.strong : AppColors.fgFaint),
          ],
        ],
      ),
    );

    return Column(
      children: [
        if (onTap == null)
          row
        else
          InkWell(onTap: onTap, splashColor: tone.strong.withValues(alpha: 0.06), child: row),
        if (divider) const Divider(height: 1, thickness: 1, indent: 72, color: AppColors.borderDefault),
      ],
    );
  }
}

/// A work detail as a small card: tinted icon, label, value.
class _Tile extends StatelessWidget {
  final IconData icon;
  final SmartTone tone;
  final String label;
  final String value;

  const _Tile({required this.icon, required this.tone, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: tone.soft, borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, color: tone.strong, size: 19),
          ),
          const SizedBox(height: UISpace.space3),
          Caption(label, color: AppColors.fgMuted),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// EN | বাং as a small sliding switch.
class _LanguageSwitch extends StatelessWidget {
  final bool english;
  final VoidCallback onTap;

  const _LanguageSwitch({required this.english, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const w = 44.0;
    final style = (Theme.of(context).textTheme.labelSmall ?? const TextStyle()).copyWith(fontWeight: FontWeight.w800);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: w * 2 + 6,
        height: 32,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: AppColors.bgMuted, borderRadius: UIRadius.pill),
        child: Stack(
          children: [
            AnimatedAlign(
              alignment: english ? Alignment.centerLeft : Alignment.centerRight,
              duration: DashboardMotion.of(context, DashboardMotion.slide),
              curve: Curves.easeOutBack,
              child: Container(
                width: w,
                decoration: const BoxDecoration(
                  borderRadius: UIRadius.pill,
                  gradient: LinearGradient(colors: [AppColors.brand500, AppColors.brand700]),
                ),
              ),
            ),
            Row(
              children: [
                for (final (label, on) in [('EN', english), ('বাং', !english)])
                  SizedBox(
                    width: w,
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: DashboardMotion.of(context, DashboardMotion.quick),
                        style: style.copyWith(color: on ? Colors.white : AppColors.fgMuted),
                        child: Text(label),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
