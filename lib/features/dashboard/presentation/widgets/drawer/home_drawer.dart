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
import 'package:gbserp/features/dashboard/presentation/cubit/dashboard_tab_cubit.dart';
import 'package:gbserp/features/dashboard/presentation/dashboard_actions.dart';
import 'package:gbserp/features/sales_order/presentation/cubit/sales_orders_cubit.dart';
import 'package:gbserp/l10n/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// The main screen's side menu, in the app's brand blue: who is signed in (initials with the
/// online dot, name, role, login) on the gradient; then Sales (new order, orders, customers,
/// approvals, customer requests) and Settings (sync with its state, language as a switch); log
/// out and the app version at the foot.
class HomeDrawer extends StatelessWidget {
  final AuthUser user;

  const HomeDrawer({super.key, required this.user});

  static final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final sync = context.watch<SyncCubit>().state;
    final english = context.watch<LocaleCubit>().state.languageCode == 'en';

    // Read now: the menu's own context is gone once it has closed.
    final orders = context.read<SalesOrdersCubit>();
    final tabs = context.read<DashboardTabCubit>();
    final auth = context.read<AuthBloc>();

    final syncTone = sync.failed > 0
        ? SmartTone.danger
        : sync.pending > 0
        ? SmartTone.warning
        : SmartTone.success;
    final syncText = sync.failed > 0
        ? l.syncHintFailed(sync.failed)
        : sync.pending > 0
        ? l.syncHintPending(sync.pending)
        : l.drawerAllSynced;

    void switchLanguage() {
      HapticFeedback.selectionClick();
      context.read<LocaleCubit>().changeLanguage(english ? 'bn' : 'en');
    }

    return Drawer(
      width: 304,
      backgroundColor: AppColors.bgDefault,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.horizontal(right: Radius.circular(28))),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(user: user),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(UISpace.space2Half, 0, UISpace.space2Half, UISpace.space4),
              children: [
                _SectionLabel(l.drawerSalesOrder),
                _Item(
                  icon: Icons.add_shopping_cart_rounded,
                  tone: SmartTone.brand,
                  label: l.salesNewTitle,
                  highlight: true,
                  onTap: () =>
                      DashboardDrawer.closeThen(context, (page) => DashboardActions.newOrder(Navigator.of(page), orders)),
                ),
                _Item(
                  icon: Icons.receipt_long_rounded,
                  tone: SmartTone.info,
                  label: l.salesOrdersTitle,
                  // The Orders tab is right here.
                  onTap: () => DashboardDrawer.closeThen(context, (_) => DashboardActions.showOrders(tabs, orders)),
                ),
                _Item(
                  icon: Icons.groups_2_outlined,
                  tone: SmartTone.success,
                  label: l.customersTitle,
                  onTap: () => DashboardDrawer.closeThen(context, (_) => tabs.show(DashboardTab.customers)),
                ),
                _Item(
                  icon: Icons.fact_check_outlined,
                  tone: SmartTone.warning,
                  label: l.approvalsTitle,
                  onTap: () => DashboardDrawer.push(context, AppRoutes.approvals),
                ),
                _Item(
                  icon: Icons.person_add_alt_1_outlined,
                  tone: SmartTone.success,
                  label: l.customerRequestsTitle,
                  onTap: () => DashboardDrawer.push(context, AppRoutes.customerRequests),
                ),
                _SectionLabel(l.drawerSettings),
                _Item(
                  icon: Icons.cloud_upload_outlined,
                  tone: syncTone,
                  label: l.syncTitle,
                  trailing: Container(
                    constraints: const BoxConstraints(maxWidth: 110),
                    padding: const EdgeInsets.symmetric(horizontal: UISpace.space2, vertical: 3),
                    decoration: BoxDecoration(color: syncTone.soft, borderRadius: UIRadius.pill),
                    child: Text(
                      syncText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: syncTone.ink, fontWeight: FontWeight.w700),
                    ),
                  ),
                  onTap: () => DashboardDrawer.push(context, AppRoutes.syncCenter),
                ),
                _Item(
                  icon: Icons.translate_rounded,
                  tone: SmartTone.info,
                  label: l.drawerLanguage,
                  chevron: false,
                  trailing: _LanguageSwitch(english: english),
                  onTap: switchLanguage,
                ),
              ],
            ),
          ),
          // Log out and the version, kept at the foot.
          DecoratedBox(
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.borderDefault))),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(UISpace.space4, UISpace.space3, UISpace.space4, UISpace.space3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Material(
                      color: AppColors.danger50,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => DashboardDrawer.closeThen(
                          context,
                          (page) => DashboardActions.confirmLogout(page, auth: auth, sync: sync),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space3),
                          child: Row(
                            children: [
                              const Icon(Icons.logout_rounded, color: AppColors.danger, size: 20),
                              const SizedBox(width: UISpace.space3),
                              Expanded(child: LabelBold(l.logout, color: AppColors.danger)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: UISpace.space2),
                    FutureBuilder<PackageInfo>(
                      future: _packageInfo,
                      builder: (context, snap) => Center(
                        child: CaptionSmall(
                          snap.data == null ? '' : '${snap.data!.appName} · ${l.profileVersion} ${snap.data!.version}',
                          color: AppColors.fgFaint,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The top of the menu: the brand gradient with a soft ring; the initials with the online dot,
/// the name, the role as a pill with the login beside it, and a close button.
class _Header extends StatelessWidget {
  final AuthUser user;

  const _Header({required this.user});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final offline = context.watch<ConnectivityCubit>().state is ConnectivityOffline;
    final initials = user.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.brand700, AppColors.brand600, AppColors.brand500],
          stops: [0, 0.55, 1],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            right: -60,
            top: -40,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.06), width: 24),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              UISpace.space4,
              MediaQuery.paddingOf(context).top + UISpace.space3,
              UISpace.space3,
              UISpace.space4,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [AppColors.brand400, AppColors.brand700],
                            ),
                          ),
                          child: Text(
                            initials.isEmpty ? '?' : initials,
                            style: text.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: offline ? AppColors.warning : const Color(0xFF4ADE80),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Material(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => Navigator.of(context).pop(),
                        child: const SizedBox.square(
                          dimension: 34,
                          child: Icon(Icons.close_rounded, color: Colors.white, size: 18),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: UISpace.space2Half),
                Text(
                  user.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: UISpace.space1),
                Wrap(
                  spacing: UISpace.space2,
                  runSpacing: UISpace.space1,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: UISpace.space2Half, vertical: 3),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: UIRadius.pill),
                      child: Text(
                        user.roleLabel,
                        style: text.labelSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (user.login.isNotEmpty) CaptionSmall(user.login, color: AppColors.brand100, maxLines: 1),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A small upper-case label over a group of items.
class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(UISpace.space2Half, UISpace.space5, 0, UISpace.space1Half),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.fgMuted,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

/// One item: a tinted icon tile, the label, then a trailing widget and a chevron. [highlight]
/// gives it a soft brand background (the main action).
class _Item extends StatelessWidget {
  final IconData icon;
  final SmartTone tone;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool chevron;
  final bool highlight;

  const _Item({
    required this.icon,
    required this.tone,
    required this.label,
    required this.onTap,
    this.trailing,
    this.chevron = true,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: highlight ? AppColors.primarySoft : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: UISpace.space2Half, vertical: UISpace.space2),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(color: tone.soft, borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon, color: tone.strong, size: 20),
                ),
                const SizedBox(width: UISpace.space3),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: highlight ? AppColors.primary : AppColors.fgDefault,
                      fontWeight: highlight ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
                if (trailing case final t?) ...[const SizedBox(width: UISpace.space2), t],
                if (chevron) ...[
                  const SizedBox(width: UISpace.space1),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.fgFaint, size: 20),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// EN | বাং as a small sliding switch; the item's own tap flips it.
class _LanguageSwitch extends StatelessWidget {
  final bool english;

  const _LanguageSwitch({required this.english});

  @override
  Widget build(BuildContext context) {
    const w = 40.0;
    final style = (Theme.of(context).textTheme.labelSmall ?? const TextStyle()).copyWith(fontWeight: FontWeight.w800);
    return Container(
      width: w * 2 + 6,
      height: 30,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: AppColors.bgMuted, borderRadius: UIRadius.pill),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: english ? Alignment.centerLeft : Alignment.centerRight,
            duration: DashboardMotion.of(context, DashboardMotion.quick),
            curve: Curves.easeOut,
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
                  child: Center(child: Text(label, style: style.copyWith(color: on ? Colors.white : AppColors.fgMuted))),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
