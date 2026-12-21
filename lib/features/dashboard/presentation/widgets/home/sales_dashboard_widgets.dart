import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/sales_order_widgets.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// Money in a few characters for a small tile: ৳950, ৳12.5k, ৳3.2L.
String compactMoney(double amount) {
  String trim(double v) => v.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
  if (amount >= 100000) return '৳${trim(amount / 100000)}L';
  if (amount >= 1000) return '৳${trim(amount / 1000)}k';
  return '৳${amount.toStringAsFixed(0)}';
}

/// The figures the dashboard shows, worked out from the orders list (no extra API).
class SalesDashboardStats {
  SalesDashboardStats(List<SalesOrder> orders, {DateTime? now}) : _now = now ?? DateTime.now() {
    final month = DateTime(_now.year, _now.month);
    // Sales are the orders sent on: waiting for approval (sales or zonal) or approved. Drafts and
    // cancelled orders are left out, and so are dollar (L/C) orders — the dashboard adds up taka.
    final live = orders.where(
      (o) =>
          o.currency == 'BDT' &&
          (o.status == SalesOrderStatus.salesApproval ||
              o.status == SalesOrderStatus.zonalApproval ||
              o.status == SalesOrderStatus.approved),
    );
    final thisMonth = live.where((o) => !o.date.isBefore(month)).toList();
    monthTotal = thisMonth.fold(0.0, (sum, o) => sum + o.total);
    monthOrders = thisMonth.length;
    monthCustomers = thisMonth.map((o) => o.customerCode).toSet().length;

    final lastMonthStart = DateTime(_now.year, _now.month - 1);
    final lastMonth = live.where((o) => !o.date.isBefore(lastMonthStart) && o.date.isBefore(month));
    lastMonthTotal = lastMonth.fold(0.0, (sum, o) => sum + o.total);
    lastMonthOrders = lastMonth.length;
    lastMonthCustomers = lastMonth.map((o) => o.customerCode).toSet().length;
    lastMonthAverage = lastMonthOrders == 0 ? 0 : lastMonthTotal / lastMonthOrders;

    averageOrder = monthOrders == 0 ? 0 : monthTotal / monthOrders;

    // The last seven days, oldest first (today last).
    final today = DateTime(_now.year, _now.month, _now.day);
    for (var i = 6; i >= 0; i--) {
      final start = today.subtract(Duration(days: i));
      final end = start.add(const Duration(days: 1));
      final total = live.where((o) => !o.date.isBefore(start) && o.date.isBefore(end)).fold(0.0, (sum, o) => sum + o.total);
      week.add((start, total));
    }

    // This month's customers by what they bought, biggest first.
    final byCustomer = <String, SalesCustomerTotal>{};
    for (final o in thisMonth) {
      final seen = byCustomer[o.customerCode];
      byCustomer[o.customerCode] = SalesCustomerTotal(
        code: o.customerCode,
        name: o.customerName,
        total: (seen?.total ?? 0) + o.total,
        orders: (seen?.orders ?? 0) + 1,
      );
    }
    topCustomers = (byCustomer.values.toList()..sort((a, b) => b.total.compareTo(a.total))).take(5).toList();

    // The last six months, oldest first.
    for (var i = 5; i >= 0; i--) {
      final start = DateTime(_now.year, _now.month - i);
      final end = DateTime(_now.year, _now.month - i + 1);
      final total = live.where((o) => !o.date.isBefore(start) && o.date.isBefore(end)).fold(0.0, (sum, o) => sum + o.total);
      months.add((start, total));
    }
  }

  final DateTime _now;
  late final double monthTotal;
  late final int monthOrders;
  late final int monthCustomers;
  late final double lastMonthTotal;
  late final int lastMonthOrders;
  late final int lastMonthCustomers;
  late final double lastMonthAverage;
  late final double averageOrder;
  final List<(DateTime, double)> months = [];
  final List<(DateTime, double)> week = [];
  late final List<SalesCustomerTotal> topCustomers;

  /// This month against last, e.g. +12.5 (%); null without last month.
  double? get change => lastMonthTotal == 0 ? null : (monthTotal - lastMonthTotal) / lastMonthTotal * 100;
}

/// The top of a dashboard card: a tinted icon tile, the title with a muted line under it, and an
/// optional figure on the right.
class _CardHeader extends StatelessWidget {
  final IconData icon;
  final SmartTone tone;
  final String title;
  final String subtitle;
  final Widget? trailing;

  const _CardHeader({required this.icon, required this.tone, required this.title, required this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: tone.soft, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: tone.strong, size: 21),
        ),
        const SizedBox(width: UISpace.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: text.titleSmall?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w800)),
              const SizedBox(height: 1),
              Caption(subtitle, color: AppColors.fgMuted, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        if (trailing case final t?) ...[const SizedBox(width: UISpace.space2), t],
      ],
    );
  }
}

/// A small pill with the change against before: green and up, red and down.
class _ChangePill extends StatelessWidget {
  final double change;
  final bool onDark;

  const _ChangePill({required this.change, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    final up = change >= 0;
    final fg = onDark ? Colors.white : (up ? AppColors.success700 : AppColors.danger700);
    final bg = onDark
        ? (up ? AppColors.success : AppColors.danger).withValues(alpha: 0.35)
        : (up ? AppColors.success50 : AppColors.danger50);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space2, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: UIRadius.pill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded, size: 13, color: fg),
          const SizedBox(width: 2),
          CaptionBold('${change.abs().toStringAsFixed(change.abs() >= 100 ? 0 : 1)}%', color: fg),
        ],
      ),
    );
  }
}

/// This month's sales in the bottom bar's brand blue: the total (counting up), the change on last
/// month with last month's figure, orders / customers / average order, and how far into the month
/// we are.
class SalesMonthHero extends StatelessWidget {
  final SalesDashboardStats stats;
  final bool loading;

  /// Just the content, to sit on a blue header of the page's own (no card of its own).
  final bool flat;

  const SalesMonthHero({super.key, required this.stats, this.loading = false, this.flat = false});

  static const _radius = BorderRadius.all(Radius.circular(26));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final change = stats.change;
    // Short in the header, where the average order sits beside it.
    final month = (flat ? DateFormat.yMMM(l.localeName) : DateFormat.yMMMM(l.localeName)).format(DateTime.now());

    final content = _content(l, change, month);
    if (flat) return content;

    return Container(
      decoration: const BoxDecoration(
        borderRadius: _radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.brand500, AppColors.brand600, AppColors.brand800],
          stops: [0, 0.5, 1],
        ),
        boxShadow: [BoxShadow(color: Color(0x40003064), blurRadius: 24, offset: Offset(0, 12))],
      ),
      child: ClipRRect(
        borderRadius: _radius,
        child: Stack(
          children: [
            Positioned(right: -46, top: -56, child: _ring(180, 24)),
            Positioned(right: 40, bottom: -70, child: _ring(120, 14)),
            Padding(
              padding: const EdgeInsets.fromLTRB(UISpace.space5, UISpace.space4, UISpace.space5, UISpace.space4),
              child: content,
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(AppLocalizations l, double? change, String month) {
    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.insights_rounded, size: 16, color: AppColors.brand100),
            const SizedBox(width: UISpace.space1Half),
            Expanded(child: Label(l.salesDashMonthValue(month), color: AppColors.brand100)),
            if (change != null) _ChangePill(change: change, onDark: true),
          ],
        ),
        const SizedBox(height: UISpace.space2),
        AnimatedOpacity(
          opacity: loading ? 0.5 : 1,
          duration: const Duration(milliseconds: 200),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            // Counts up from 0 on landing, then glides to each new total.
            child: DashboardCountUp(
              value: stats.monthTotal,
              delay: const Duration(milliseconds: 150),
              format: money,
              builder: (text) => HeadlineLarge(text, color: Colors.white),
            ),
          ),
        ),
        if (stats.lastMonthTotal > 0) ...[
          const SizedBox(height: 2),
          Caption(l.salesDashLastMonth(compactMoney(stats.lastMonthTotal)), color: AppColors.brand100),
        ],
      ],
    );
    if (!flat) return main;

    // On the header: the month's sales, and the average order beside them in a frosted box.
    final avgBefore = stats.lastMonthAverage;
    final avgChange = avgBefore == 0 ? null : (stats.averageOrder - avgBefore) / avgBefore * 100;
    // The sales sit level with the middle of the box beside them.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: main),
        const SizedBox(width: UISpace.space3),
        Container(
          width: 118,
          padding: const EdgeInsets.fromLTRB(UISpace.space3, UISpace.space2Half, UISpace.space2Half, UISpace.space2Half),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: CaptionSmall(l.salesDashAvgOrder, color: AppColors.brand100, maxLines: 1)),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(color: AppColors.warning, shape: BoxShape.circle),
                    child: const Icon(Icons.functions_rounded, size: 14, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: TitleLarge(compactMoney(stats.averageOrder), color: Colors.white),
              ),
              const SizedBox(height: UISpace.space1Half),
              if (avgChange != null)
                _ChangePill(change: avgChange, onDark: true)
              else
                CaptionSmall(l.salesDashNoLastMonth, color: AppColors.brand100, maxLines: 1),
            ],
          ),
        ),
      ],
    );
  }

  static Widget _ring(double size, double width) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: width),
    ),
  );
}

/// This month's orders and customers as two cards side by side (the average order is on the
/// header): the label with a round coloured icon, the figure, a thin bar of this month against
/// last, and the change on last month.
class SalesFigureCards extends StatelessWidget {
  final SalesDashboardStats stats;

  const SalesFigureCards({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _KpiCard(
            label: l.salesDashOrders,
            value: '${stats.monthOrders}',
            now: stats.monthOrders.toDouble(),
            before: stats.lastMonthOrders.toDouble(),
            icon: Icons.receipt_long_rounded,
            tone: SmartTone.brand,
          ),
        ),
        const SizedBox(width: UISpace.space3),
        Expanded(
          child: _KpiCard(
            label: l.salesDashCustomers,
            value: '${stats.monthCustomers}',
            now: stats.monthCustomers.toDouble(),
            before: stats.lastMonthCustomers.toDouble(),
            icon: Icons.storefront_rounded,
            tone: SmartTone.success,
          ),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final double now;
  final double before;
  final IconData icon;
  final SmartTone tone;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.now,
    required this.before,
    required this.icon,
    required this.tone,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final top = max(now, before);
    // This month against last: full when ahead of it.
    final share = top == 0 ? 0.0 : now / top;
    final change = before == 0 ? null : (now - before) / before * 100;

    return SoftCard(
        padding: const EdgeInsets.all(UISpace.space3Half),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Caption(label, color: AppColors.fgMuted, maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          value,
                          maxLines: 1,
                          style: text.headlineSmall?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: UISpace.space2),
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: tone.strong,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: tone.strong.withValues(alpha: 0.33), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: Icon(icon, size: 19, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: UISpace.space3),
            AnimatedProgressBarWidget(value: share, activeColor: tone.strong, trackColor: tone.soft, minHeight: 5),
            const SizedBox(height: UISpace.space2Half),
            Row(
              children: [
                if (change != null) ...[
                  _ChangePill(change: change),
                  const SizedBox(width: UISpace.space1Half),
                  Expanded(child: CaptionSmall(l.salesDashFromLastMonth, color: AppColors.fgMuted, maxLines: 1)),
                ] else
                  Expanded(child: CaptionSmall(l.salesDashNoLastMonth, color: AppColors.fgMuted, maxLines: 1)),
              ],
            ),
          ],
        ),
    );
  }
}

/// One customer's purchases this month.
class SalesCustomerTotal {
  final String code;
  final String name;
  final double total;
  final int orders;

  const SalesCustomerTotal({required this.code, required this.name, required this.total, required this.orders});
}

/// One column of a bar chart: a soft full-height track with the bar growing in it, the figure
/// over it when [showValue], and the label under it.
class _Bar extends StatelessWidget {
  final double share;
  final String label;
  final String value;
  final bool showValue;
  final bool current;
  final bool best;
  final int index;

  const _Bar({
    required this.share,
    required this.label,
    required this.value,
    required this.showValue,
    required this.current,
    required this.best,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final colors = best || current
        ? const [AppColors.brand400, AppColors.brand600]
        : const [AppColors.brand200, AppColors.brand300];
    return Column(
      children: [
        SizedBox(
          height: 16,
          child: showValue
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  child: CaptionBold(value, color: best || current ? AppColors.primary : AppColors.fgMuted),
                )
              : null,
        ),
        const SizedBox(height: UISpace.space1),
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(color: AppColors.bgMuted.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(8)),
            alignment: Alignment.bottomCenter,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: share),
              duration: DashboardMotion.of(context, Duration(milliseconds: 500 + index * 50)),
              curve: Curves.easeOutCubic,
              builder: (context, t, _) => FractionallySizedBox(
                heightFactor: share == 0 ? 0 : t.clamp(0.06, 1.0),
                widthFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors),
                    boxShadow: best ? const [BoxShadow(color: Color(0x330057B8), blurRadius: 8, offset: Offset(0, 3))] : null,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: UISpace.space1Half),
        SizedBox(
          height: 20,
          child: current
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: UISpace.space1Half),
                  decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: UIRadius.pill),
                  alignment: Alignment.center,
                  child: FittedBox(fit: BoxFit.scaleDown, child: CaptionBold(label, color: AppColors.primary)),
                )
              : FittedBox(fit: BoxFit.scaleDown, child: CaptionSmall(label, color: AppColors.fgMuted)),
        ),
      ],
    );
  }
}

/// The last seven days as bars in soft tracks: the best day and today in brand blue with their
/// figures, the week's total on the right.
class SalesWeekCard extends StatelessWidget {
  final List<(DateTime, double)> days;

  const SalesWeekCard({super.key, required this.days});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final top = days.fold(0.0, (m, e) => max(m, e.$2));
    final total = days.fold(0.0, (sum, e) => sum + e.$2);
    final weekday = DateFormat.E(l.localeName);
    final bestIndex = top == 0 ? -1 : days.indexWhere((d) => d.$2 == top);

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHeader(
            icon: Icons.calendar_view_week_rounded,
            tone: SmartTone.brand,
            title: l.salesDashWeekTitle,
            subtitle: l.salesDashLast7Days,
            trailing: TitleSmall(compactMoney(total), color: AppColors.primary),
          ),
          const SizedBox(height: UISpace.space4),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, (day, value)) in days.indexed)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: _Bar(
                        index: i,
                        share: top == 0 ? 0 : value / top,
                        value: compactMoney(value),
                        showValue: value > 0 && (i == bestIndex || i == days.length - 1),
                        current: i == days.length - 1,
                        best: i == bestIndex,
                        label: i == days.length - 1 ? l.salesDashToday : weekday.format(day),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// This month's biggest customers: a medal for the first three, initials, name and code, orders,
/// the amount and its share of the month, with a bar against the biggest.
class SalesTopCustomersCard extends StatelessWidget {
  final List<SalesCustomerTotal> customers;

  /// This month's sales, for each customer's share; 0 hides it.
  final double monthTotal;

  const SalesTopCustomersCard({super.key, required this.customers, this.monthTotal = 0});

  static const _medals = [
    (Color(0xFFF5B301), Color(0xFFFFF6D6)),
    (Color(0xFF8B95A3), Color(0xFFEEF0F3)),
    (Color(0xFFC77B3A), Color(0xFFFBEBDD)),
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final top = customers.isEmpty ? 0.0 : customers.first.total;

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHeader(
            icon: Icons.emoji_events_outlined,
            tone: SmartTone.warning,
            title: l.salesDashTopCustomersTitle,
            subtitle: l.salesDashTopCustomersBody,
          ),
          const SizedBox(height: UISpace.space4),
          if (customers.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: UISpace.space4),
              child: Center(child: BodySmall(l.salesDashNoSalesYet, color: AppColors.fgMuted)),
            )
          else
            for (final (i, customer) in customers.indexed) ...[
              if (i > 0) const Divider(height: UISpace.space5, thickness: 1, color: AppColors.borderDefault),
              Row(
                children: [
                  // Rank: gold, silver, bronze, then plain.
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: i < 3 ? _medals[i].$2 : AppColors.bgMuted,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          _initials(customer.name),
                          style: text.labelLarge?.copyWith(
                            color: i < 3 ? _medals[i].$1 : AppColors.fgSoft,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Positioned(
                        right: -3,
                        bottom: -3,
                        child: Container(
                          width: 18,
                          height: 18,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: i < 3 ? _medals[i].$1 : AppColors.fgMuted,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800, height: 1),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: UISpace.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: LabelBold(customer.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
                            const SizedBox(width: UISpace.space2),
                            LabelBold(compactMoney(customer.total), color: AppColors.primary),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Expanded(
                              child: Caption(
                                '${customer.code} · ${l.salesDashOrderCount(customer.orders)}',
                                color: AppColors.fgMuted,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (monthTotal > 0)
                              CaptionSmall(
                                l.salesDashShare((customer.total / monthTotal * 100).round()),
                                color: AppColors.fgMuted,
                              ),
                          ],
                        ),
                        const SizedBox(height: UISpace.space1Half),
                        AnimatedProgressBarWidget(
                          value: top == 0 ? 0.0 : customer.total / top,
                          activeColor: i < 3 ? _medals[i].$1 : AppColors.primary,
                          trackColor: AppColors.bgMuted,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
        ],
      ),
    );
  }

  static String _initials(String name) {
    final words = name
        .replaceAll(RegExp(r'[^A-Za-z0-9\u0980-\u09FF ]'), ' ')
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2);
    final out = words.map((w) => w[0].toUpperCase()).join();
    return out.isEmpty ? '?' : out;
  }
}

/// Sales per month for the last six months as bars in soft tracks, this month in brand blue, and
/// this month against last on the right.
class SalesTrendCard extends StatelessWidget {
  final List<(DateTime, double)> months;

  const SalesTrendCard({super.key, required this.months});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final top = months.fold(0.0, (m, e) => max(m, e.$2));
    final label = DateFormat.MMM(l.localeName);
    final bestIndex = top == 0 ? -1 : months.indexWhere((m) => m.$2 == top);
    final now = months.isEmpty ? 0.0 : months.last.$2;
    final before = months.length < 2 ? 0.0 : months[months.length - 2].$2;
    final change = before == 0 ? null : (now - before) / before * 100;

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHeader(
            icon: Icons.bar_chart_rounded,
            tone: SmartTone.info,
            title: l.salesDashTrendTitle,
            subtitle: l.salesDashTrendBody,
            trailing: change == null ? null : _ChangePill(change: change),
          ),
          const SizedBox(height: UISpace.space4),
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, (month, total)) in months.indexed)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: UISpace.space1),
                      child: _Bar(
                        index: i,
                        share: top == 0 ? 0 : total / top,
                        value: total == 0 ? '–' : compactMoney(total),
                        showValue: true,
                        current: i == months.length - 1,
                        best: i == bestIndex,
                        label: label.format(month),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
