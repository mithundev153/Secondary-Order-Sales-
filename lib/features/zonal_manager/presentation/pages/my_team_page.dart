import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/material.dart';
import 'package:gbserp/core/di/service_locator.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/dashboard/presentation/widgets/home/sales_dashboard_widgets.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/domain/repositories/sales_order_repository.dart';
import 'package:gbserp/features/sales_order/presentation/cubit/sales_orders_cubit.dart';
import 'package:gbserp/features/sales_order/presentation/pages/sales_orders_page.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// A zonal / divisional manager's salespeople: everyone who has sold in their area. Each shows
/// this month's sales and orders, what of theirs waits for approval, and when they last took an
/// order (red after 30 days); the busiest this month first. A tap opens their orders.
///
/// The month's figures and the waiting orders come from the dashboard (passed in); the team
/// itself from Odoo.
class MyTeamPage extends StatefulWidget {
  /// The area's orders the dashboard holds (the last six months).
  final List<SalesOrder> orders;

  /// The orders waiting for this manager's approval.
  final List<SalesOrder> waiting;

  const MyTeamPage({super.key, this.orders = const [], this.waiting = const []});

  @override
  State<MyTeamPage> createState() => _MyTeamPageState();
}

class _MyTeamPageState extends State<MyTeamPage> {
  final _repository = sl<SalesOrderRepository>();
  late Future<Either<Failure, List<TeamMember>>> _team = _repository.getTeam();

  Future<void> _reload() async {
    final next = _repository.getTeam();
    setState(() => _team = next);
    await next;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final stats = SalesDashboardStats(widget.orders);
    final month = {for (final s in stats.salespeople) s.id: s};
    final waiting = <int, int>{};
    for (final o in widget.waiting) {
      if (o.salespersonId case final id?) waiting[id] = (waiting[id] ?? 0) + 1;
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: PrimaryAppBarWidget(title: l.teamTitle),
      body: FutureBuilder<Either<Failure, List<TeamMember>>>(
        future: _team,
        builder: (context, snap) {
          final result = snap.data;
          if (result == null) return const SkeletonList();
          return result.fold(
            (failure) => SmartErrorState(message: ErrorText.ofFailure(l, failure), onRetry: _reload),
            (team) {
              // Busiest this month first, then the most recent order.
              final members = team.toList()
                ..sort((a, b) {
                  final byMonth = (month[b.id]?.total ?? 0).compareTo(month[a.id]?.total ?? 0);
                  if (byMonth != 0) return byMonth;
                  return (b.lastOrder ?? DateTime(1900)).compareTo(a.lastOrder ?? DateTime(1900));
                });
              final active = members.where((m) => (month[m.id]?.orders ?? 0) > 0).length;
              final top = members.isEmpty ? 0.0 : (month[members.first.id]?.total ?? 0);

              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _reload,
                child: members.isEmpty
                    ? LayoutBuilder(
                        builder: (context, box) => ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: box.maxHeight,
                              child: Center(child: SmartEmptyState(icon: Icons.groups_outlined, title: l.teamEmpty)),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          UISpace.paddingM,
                          UISpace.space4,
                          UISpace.paddingM,
                          MediaQuery.paddingOf(context).bottom + UISpace.space6,
                        ),
                        itemCount: members.length + 1,
                        separatorBuilder: (_, i) => SizedBox(height: i == 0 ? UISpace.space3 : UISpace.space2Half),
                        itemBuilder: (context, i) {
                          if (i == 0) {
                            return Caption(
                              '${l.teamMembers(members.length)} · ${l.teamActiveThisMonth(active)} · ${compactMoney(stats.monthTotal)}',
                              color: AppColors.fgMuted,
                            );
                          }
                          final m = members[i - 1];
                          return _MemberCard(
                            member: m,
                            month: month[m.id],
                            waiting: waiting[m.id] ?? 0,
                            top: top,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(builder: (_) => TeamMemberOrdersPage(member: m)),
                            ),
                          );
                        },
                      ),
              );
            },
          );
        },
      ),
    );
  }
}

/// One salesperson: initials, name, this month's sales and orders with a bar against the best,
/// what waits for approval, and how long since their last order.
class _MemberCard extends StatelessWidget {
  final TeamMember member;
  final SalesCustomerTotal? month;
  final int waiting;
  final double top;
  final VoidCallback onTap;

  const _MemberCard({required this.member, required this.month, required this.waiting, required this.top, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final sold = month?.total ?? 0;
    final days = member.lastOrder == null ? null : DateTime.now().difference(member.lastOrder!).inDays;
    final quiet = days == null || days >= 30;
    final tone = sold > 0 ? SmartTone.brand : (quiet ? SmartTone.danger : SmartTone.neutral);
    final name = member.name.replaceAll(RegExp(r'\s*\((SO|ZM|DM)\)\s*$'), '');
    final initials = name
        .replaceAll(RegExp(r'[^A-Za-z\u0980-\u09FF ]'), ' ')
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && w.toLowerCase() != 'md')
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.all(UISpace.space3),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tone.soft,
              shape: BoxShape.circle,
              border: Border.all(color: tone.strong.withValues(alpha: 0.35), width: 2),
            ),
            child: Text(
              initials.isEmpty ? '?' : initials,
              style: text.titleSmall?.copyWith(color: tone.ink, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: UISpace.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (waiting > 0)
                      Container(
                        margin: const EdgeInsets.only(left: UISpace.space2),
                        padding: const EdgeInsets.symmetric(horizontal: UISpace.space2, vertical: 2),
                        decoration: BoxDecoration(color: AppColors.warning50, borderRadius: UIRadius.pill),
                        child: CaptionBold(l.teamWaiting(waiting), color: AppColors.warning700),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      child: Caption(
                        sold > 0
                            ? '${l.salesDashThisMonth}: ${l.salesDashOrderCount(month!.orders)}'
                            : l.teamNoSalesThisMonth,
                        color: AppColors.fgMuted,
                        maxLines: 1,
                      ),
                    ),
                    if (sold > 0) LabelBold(compactMoney(sold), color: AppColors.primary),
                  ],
                ),
                if (sold > 0) ...[
                  const SizedBox(height: UISpace.space1Half),
                  AnimatedProgressBarWidget(value: top == 0 ? 0.0 : sold / top, activeColor: AppColors.primary, trackColor: AppColors.bgMuted),
                ],
                const SizedBox(height: UISpace.space1),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(color: quiet ? AppColors.danger : AppColors.success, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: UISpace.space1Half),
                    Expanded(
                      child: CaptionSmall(
                        days == null
                            ? l.customersNeverOrdered
                            : days == 0
                            ? l.customersOrderedToday
                            : l.customersLastOrder(days),
                        color: quiet ? AppColors.danger : AppColors.fgMuted,
                        maxLines: 1,
                      ),
                    ),
                    CaptionSmall(l.teamAllOrders(member.orders), color: AppColors.fgFaint),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.fgFaint),
        ],
      ),
    );
  }
}

/// One salesperson's orders in the manager's area, with the usual search and filters.
class TeamMemberOrdersPage extends StatefulWidget {
  final TeamMember member;

  const TeamMemberOrdersPage({super.key, required this.member});

  @override
  State<TeamMemberOrdersPage> createState() => _TeamMemberOrdersPageState();
}

class _TeamMemberOrdersPageState extends State<TeamMemberOrdersPage> {
  late final SalesOrdersCubit _cubit = SalesOrdersCubit(sl(), salespersonId: widget.member.id)..load();

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: PrimaryAppBarWidget(title: widget.member.name.replaceAll(RegExp(r'\s*\((SO|ZM|DM)\)\s*$'), '')),
      body: SalesOrdersView(
        cubit: _cubit,
        padding: EdgeInsets.fromLTRB(
          UISpace.paddingM,
          UISpace.space3,
          UISpace.paddingM,
          MediaQuery.paddingOf(context).bottom + UISpace.space6,
        ),
      ),
    );
  }
}
