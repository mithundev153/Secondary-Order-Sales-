import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:job_play/core/common/connectivity/connectivity_cubit.dart';
import 'package:job_play/core/common/connectivity/connectivity_state.dart';
import 'package:job_play/core/common/localization/language_drawer_action.dart';
import 'package:job_play/core/common/localization/locale_cubit.dart';
import 'package:job_play/core/di/service_locator.dart';
import 'package:job_play/core/error/error_text.dart';
import 'package:job_play/core/network/environment.dart';
import 'package:job_play/core/offline/presentation/widgets/offline_status_banner.dart';
import 'package:job_play/core/offline/sync/sync_cubit.dart';
import 'package:job_play/core/presentation/smart/smart.dart';
import 'package:job_play/core/routes/app_routes.dart';
import 'package:job_play/core/socket/socket_client.dart';
import 'package:job_play/core/socket/socket_cubit.dart';
import 'package:job_play/core/theme/app_colors.dart';
import 'package:job_play/core/utils/asset_icons.dart';
import 'package:job_play/core/utils/ui_spacing.dart';
import 'package:job_play/features/auth/domain/entities/auth_user.dart';
import 'package:job_play/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:job_play/features/auth/presentation/bloc/auth_event.dart';
import 'package:job_play/features/auth/presentation/bloc/auth_state.dart';
import 'package:job_play/features/dashboard/presentation/cubit/dashboard_summary_cubit.dart';
import 'package:job_play/features/dashboard/presentation/widgets/home/home_access_card.dart';
import 'package:job_play/features/dashboard/presentation/widgets/home/home_hero_card.dart';
import 'package:job_play/features/dashboard/presentation/widgets/home/home_quick_actions.dart';
import 'package:job_play/features/dashboard/presentation/widgets/home/home_summary_card.dart';
import 'package:job_play/features/dashboard/presentation/widgets/home/home_top_bar.dart';
import 'package:job_play/l10n/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// The home after sign-in, its own design: a greeting with the avatar (which slides the side menu
/// in, as before), a raised brand card with the role, the date and three live figures,
/// shortcut tiles, what the account may do, and a place for the first feature. Everything is
/// built from the smart kit, so it shares its 3D look.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  late final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();

  /// The figures: from the server when it can be reached, from the phone otherwise.
  late final DashboardSummaryCubit _summary = sl<DashboardSummaryCubit>()..load();

  @override
  void dispose() {
    _summary.close();
    super.dispose();
  }

  void _openDrawer() => _scaffoldKey.currentState?.openDrawer();

  /// Pull to refresh: sends what is waiting in the outbox and reloads the figures. Offline, the
  /// saved figures stay and a toast says why nothing new came.
  Future<void> _refresh() async {
    final l = AppLocalizations.of(context)!;
    final results = await Future.wait([context.read<SyncCubit>().syncNow().then((_) => null), _summary.load()]);
    final failure = results.last;
    if (mounted && failure != null && _summary.state.summary != null) {
      SmartToast.warning(context, ErrorText.ofFailure(l, failure));
    }
  }

  void _switchLanguage() {
    final locale = context.read<LocaleCubit>();
    locale.changeLanguage(locale.state.languageCode == 'en' ? 'bn' : 'en');
  }

  void _openUiKit() => Navigator.of(context).pushNamed(AppRoutes.uiKit);

  Future<void> _confirmLogout() async {
    final l = AppLocalizations.of(context)!;
    final auth = context.read<AuthBloc>();
    final sync = context.read<SyncCubit>().state;
    // Log out deletes the offline data, so changes that never reached the server are lost.
    final unsynced = sync.pending + sync.failed;

    final confirmed = await SmartDialog.confirm(
      context: context,
      icon: unsynced > 0 ? Icons.cloud_off_rounded : Icons.logout_rounded,
      tone: SmartTone.danger,
      title: l.logoutTitle,
      message: unsynced > 0 ? l.logoutUnsyncedMessage(unsynced) : l.logoutMessage,
      confirmText: l.logout,
      cancelText: l.cancel,
    );
    if (confirmed ?? false) auth.add(const LogoutRequested());
  }

  Future<void> _confirmExit() async {
    final l = AppLocalizations.of(context)!;
    final exit = await SmartDialog.confirm(
      context: context,
      icon: Icons.exit_to_app_rounded,
      title: l.exitAppTitle,
      message: l.exitAppDescription,
      confirmText: l.exitButton,
      cancelText: l.cancel,
    );
    if (exit ?? false) await SystemNavigator.pop();
  }

  /// The side menu, as on the old dashboard: who is signed in with their email and phone, the
  /// language switch, the UI kit (developers), and log out at the bottom.
  /// The live connection's state in words and colour, for the Developer section.
  (String, DashboardTone) _socketLabel(AppLocalizations l, SocketStatus status) => switch (status) {
    SocketStatus.connected => (l.socketConnected, DashboardTone.success),
    SocketStatus.connecting => (l.socketConnecting, DashboardTone.info),
    SocketStatus.reconnecting => (l.socketReconnecting, DashboardTone.warning),
    SocketStatus.unauthorized => (l.socketUnauthorized, DashboardTone.danger),
    SocketStatus.off => (l.socketOff, DashboardTone.warning),
  };

  Widget _drawer(AppLocalizations l, AuthUser user, SyncState sync, SocketStatus socket) {
    final (socketText, socketTone) = _socketLabel(l, socket);

    return DashboardDrawer(
      name: user.name,
      subtitle: user.roleLabel,
      avatarShape: DashboardAvatarShape.forRole(user.userRole),
      details: [
        if (user.login.isNotEmpty) DashboardDrawerDetail(icon: AssetIcons.mail, label: l.dashboardAccountLogin, value: user.login),
        if (user.phone.isNotEmpty) DashboardDrawerDetail(icon: AssetIcons.phone, label: l.dashboardAccountPhone, value: user.phone),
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
      ],
      footerAction: DashboardDrawerAction(
        icon: AssetIcons.logOut,
        tone: DashboardTone.danger,
        label: l.logout,
        subtitle: l.logoutHint,
        onTap: () => DashboardDrawer.closeThen(context, (_) => _confirmLogout()),
      ),
    );
  }

  List<HomeAction> _actions(AppLocalizations l, AuthUser user) => [
    HomeAction(
      icon: Icons.event_available_rounded,
      label: l.quickLeave,
      tone: SmartTone.info,
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.leaveApply),
    ),
    HomeAction(icon: Icons.person_outline_rounded, label: l.quickProfile, tone: SmartTone.brand, onTap: _openDrawer),
    HomeAction(icon: Icons.translate_rounded, label: l.quickLanguage, tone: SmartTone.success, onTap: _switchLanguage),
    if (!EnvironmentConfig.isProd)
      HomeAction(icon: Icons.view_in_ar_rounded, label: l.quickUiKit, tone: SmartTone.warning, onTap: _openUiKit),
    HomeAction(icon: Icons.logout_rounded, label: l.quickLogout, tone: SmartTone.danger, onTap: _confirmLogout),
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;

    return MultiBlocListener(
      listeners: [
        // Back online: fresh figures.
        BlocListener<ConnectivityCubit, ConnectivityState>(
          listenWhen: (previous, current) => previous is ConnectivityOffline && current is ConnectivityOnline,
          listener: (context, _) => _summary.load(),
        ),
        // An offline sign-in just got its real session: fresh figures, and say so.
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              previous is Authenticated && previous.offline && current is Authenticated && !current.offline,
          listener: (context, _) {
            _summary.load();
            SmartToast.success(context, l.offlineSessionResumed);
          },
        ),
      ],
      child: _page(l, text),
    );
  }

  Widget _page(AppLocalizations l, TextTheme text) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (_, current) => current is Unauthenticated,
      listener: (context, _) => Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.signIn, (_) => false),
      buildWhen: (_, current) => current is Authenticated,
      builder: (context, state) {
        if (state is! Authenticated) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        final user = state.user;
        final sync = context.watch<SyncCubit>().state;
        final socket = context.watch<SocketCubit>().state;

        Widget section(String title) => Padding(
          padding: const EdgeInsets.only(top: UISpace.space6, bottom: UISpace.space3),
          child: Text(title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault)),
        );

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _confirmExit();
          },
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.dark,
            child: Scaffold(
              key: _scaffoldKey,
              backgroundColor: AppColors.bg,
              drawer: _drawer(l, user, sync, socket),
              body: BlocBuilder<ConnectivityCubit, ConnectivityState>(
                builder: (context, connectivity) {
                  // Signed in on the phone only counts as offline too: nothing comes from the server yet.
                  final offline = connectivity is ConnectivityOffline || state.offline;

                  return RefreshIndicator(
                    onRefresh: _refresh,
                    color: AppColors.primary,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      // Bottom: clear of the phone's navigation bar, with room for the last card's
                      // shadow, so nothing is cut off at the end of the scroll.
                      padding: EdgeInsets.fromLTRB(
                        UISpace.paddingM,
                        MediaQuery.paddingOf(context).top + UISpace.space4,
                        UISpace.paddingM,
                        MediaQuery.paddingOf(context).bottom + UISpace.space8,
                      ),
                      children: [
                        HomeTopBar(name: user.name, offline: offline, onAvatarTap: _openDrawer),
                        const SizedBox(height: UISpace.space5),
                        const OfflineStatusBanner(padding: EdgeInsets.only(bottom: UISpace.space5)),
                        FutureBuilder<PackageInfo>(
                          future: _packageInfo,
                          builder: (context, snapshot) =>
                              HomeHeroCard(user: user, offline: offline, version: snapshot.data?.version ?? ''),
                        ),
                        const SizedBox(height: UISpace.space4),
                        BlocBuilder<DashboardSummaryCubit, DashboardSummaryState>(
                          bloc: _summary,
                          builder: (context, summary) => HomeSummaryCard(state: summary, onRetry: _summary.load),
                        ),
                        section(l.quickActionsTitle),
                        HomeQuickActions(actions: _actions(l, user)),
                        const SizedBox(height: UISpace.space6),
                        HomeAccessCard(permissions: user.permissions),
                        const SizedBox(height: UISpace.space4),
                        // Leave: the first real feature — works offline too.
                        SmartCard(
                          accent: SmartTone.info,
                          icon: Icons.event_available_rounded,
                          iconTone: SmartTone.info,
                          title: l.leaveApplyTitle,
                          subtitle: l.leaveCardBody,
                          action: l.leaveMyTitle,
                          onAction: () => Navigator.of(context).pushNamed(AppRoutes.leaveRequests),
                          child: SmartButton.primary(
                            label: l.leaveApplyTitle,
                            icon: Icons.add_rounded,
                            size: SmartButtonSize.md,
                            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.leaveApply),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
