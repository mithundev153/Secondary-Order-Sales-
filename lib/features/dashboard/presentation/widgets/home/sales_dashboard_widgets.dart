import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

/// A short figure (৳3.2k, ৳2.5L) that shows the amount in full in a bubble when tapped.
Widget _fullOnTap(double amount, Widget child, {String? label}) =>
    DashboardAmountTooltip(value: amount, format: money, label: label, child: child);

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

    todayTotal = week.last.$2;
    todayOrders = live.where((o) => !o.date.isBefore(today) && o.date.isBefore(today.add(const Duration(days: 1)))).length;
    weekTotal = week.fold(0.0, (sum, d) => sum + d.$2);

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
    allCustomers = byCustomer.values.toList()..sort((a, b) => b.total.compareTo(a.total));

    // This month's salespeople by what they sold (a manager's team), biggest first.
    final bySeller = <int, SalesCustomerTotal>{};
    for (final o in thisMonth) {
      final id = o.salespersonId;
      if (id == null) continue;
      final seen = bySeller[id];
      bySeller[id] = SalesCustomerTotal(
        code: '',
        name: o.salespersonName,
        total: (seen?.total ?? 0) + o.total,
        orders: (seen?.orders ?? 0) + 1,
        id: id,
      );
    }
    salespeople = bySeller.values.toList()..sort((a, b) => b.total.compareTo(a.total));
    topCustomers = allCustomers.take(SalesTopCustomersCard.shown).toList();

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

  /// Every customer who bought this month, biggest first.
  late final List<SalesCustomerTotal> allCustomers;

  /// This month's salespeople (a manager's team) by sales, biggest first; [SalesCustomerTotal.id]
  /// is the salesperson.
  late final List<SalesCustomerTotal> salespeople;
  late final double todayTotal;
  late final int todayOrders;
  late final double weekTotal;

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

/// This month's sales for the blue header: the month, and its total (counting up) with a pill
/// beside it — the change on last month, or "New this month" when last month had none.
class SalesMonthHero extends StatelessWidget {
  final SalesDashboardStats stats;
  final bool loading;

  /// The line over the total; "Sales in <month>" when null.
  final String Function(String month)? title;

  const SalesMonthHero({super.key, required this.stats, this.loading = false, this.title});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final change = stats.change;
    final month = DateFormat.yMMMM(l.localeName).format(DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Label(title?.call(month) ?? l.salesDashMonthValue(month), color: AppColors.brand100),
        const SizedBox(height: 2),
        Row(
          children: [
            Flexible(
              child: AnimatedOpacity(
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
            ),
            const SizedBox(width: UISpace.space2Half),
            if (change != null)
              _ChangePill(change: change, onDark: true)
            else if (stats.monthTotal > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: UISpace.space2Half, vertical: 3),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: UIRadius.pill),
                child: CaptionBold(l.salesDashNewThisMonth, color: Colors.white),
              ),
          ],
        ),
      ],
    );
  }
}

/// This month's orders, customers and average order in one white card that sits over the foot
/// of the blue header: three columns split by hairlines, each a tinted round icon over the figure
/// and its label.
class SalesFigureCards extends StatelessWidget {
  final SalesDashboardStats stats;

  const SalesFigureCards({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;

    Widget column(IconData icon, SmartTone tone, String label, String value, {double? amount}) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: UISpace.space2),
        child: Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: tone.soft, shape: BoxShape.circle),
              child: Icon(icon, size: 18, color: tone.strong),
            ),
            const SizedBox(height: UISpace.space2),
            () {
              final figure = FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  maxLines: 1,
                  style: text.titleLarge?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w800),
                ),
              );
              return amount == null ? figure : _fullOnTap(amount, figure, label: label);
            }(),
            FittedBox(fit: BoxFit.scaleDown, child: Caption(label, color: AppColors.fgMuted, maxLines: 1)),
          ],
        ),
      ),
    );

    const divider = VerticalDivider(width: 1, thickness: 1, indent: 4, endIndent: 4, color: AppColors.borderDefault);

    return DecoratedBox(
      // A deeper shadow than the other cards: it floats over the header.
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Color(0x1A0F172A), blurRadius: 18, offset: Offset(0, 8))],
      ),
      child: SoftCard(
        radius: const BorderRadius.all(Radius.circular(22)),
        padding: const EdgeInsets.symmetric(vertical: UISpace.space3Half),
        child: IntrinsicHeight(
          child: Row(
            children: [
              column(Icons.receipt_long_rounded, SmartTone.brand, l.salesDashOrders, '${stats.monthOrders}'),
              divider,
              column(Icons.storefront_rounded, SmartTone.success, l.salesDashCustomers, '${stats.monthCustomers}'),
              divider,
              column(
                Icons.functions_rounded,
                SmartTone.warning,
                l.salesDashAvgOrder,
                compactMoney(stats.averageOrder),
                amount: stats.averageOrder,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Today in one line: today's sales and orders on the left, the week's best day on the right.
class SalesTodayCard extends StatelessWidget {
  final SalesDashboardStats stats;

  const SalesTodayCard({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final best = stats.week.fold<(DateTime, double)?>(null, (b, d) => d.$2 > (b?.$2 ?? 0) ? d : b);

    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space3Half, vertical: UISpace.space3),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: const Color(0xFFFFF6D6), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.wb_sunny_outlined, size: 20, color: Color(0xFFE0A100)),
          ),
          const SizedBox(width: UISpace.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Caption(l.salesDashToday, color: AppColors.fgMuted),
                _fullOnTap(
                  stats.todayTotal,
                  label: l.salesDashToday,
                  Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: compactMoney(stats.todayTotal),
                        style: text.titleMedium?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w800),
                      ),
                      TextSpan(
                        text: ' · ${l.salesDashOrderCount(stats.todayOrders)}',
                        style: text.bodySmall?.copyWith(color: AppColors.fgMuted),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          if (best != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Caption(l.salesDashBestDay, color: AppColors.fgMuted),
                _fullOnTap(
                  best.$2,
                  label: l.salesDashBestDay,
                  Text(
                    '${DateFormat.E(l.localeName).format(best.$1)} · ${compactMoney(best.$2)}',
                    style: text.labelLarge?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Figures as rows, newest first: the label, a bar against the biggest, and the amount; the first
/// row (today, or this month) in brand blue.
class _Rows extends StatelessWidget {
  final List<(String, double)> items;

  const _Rows({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final top = items.fold(0.0, (m, e) => max(m, e.$2));
    return Column(
      children: [
        for (final (i, (label, total)) in items.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: UISpace.space1Half),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  child: i == 0
                      ? CaptionBold(label, color: AppColors.primary, maxLines: 1)
                      : Caption(label, color: AppColors.fgMuted, maxLines: 1),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: UIRadius.pill,
                    child: Container(
                      height: 10,
                      color: AppColors.bgMuted,
                      alignment: Alignment.centerLeft,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: top == 0 ? 0 : total / top),
                        duration: DashboardMotion.of(context, Duration(milliseconds: 500 + i * 50)),
                        curve: Curves.easeOutCubic,
                        builder: (context, t, _) => FractionallySizedBox(
                          widthFactor: t,
                          heightFactor: 1,
                          child: const DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: UIRadius.pill,
                              gradient: LinearGradient(colors: [AppColors.brand300, AppColors.brand600]),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 56,
                  child: () {
                    final figure = Text(
                      total == 0 ? '–' : compactMoney(total),
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: total == 0 ? AppColors.fgFaint : AppColors.fgDefault,
                        fontWeight: FontWeight.w700,
                      ),
                    );
                    return total == 0 ? figure : _fullOnTap(total, figure, label: label);
                  }(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Sales in one card with a Week | 6 mo switch: the last seven days or the last six months as
/// rows of bars, newest first. The line under the title gives the total of the view shown.
class SalesChartCard extends StatefulWidget {
  final List<(DateTime, double)> week;
  final List<(DateTime, double)> months;

  const SalesChartCard({super.key, required this.week, required this.months});

  @override
  State<SalesChartCard> createState() => _SalesChartCardState();
}

class _SalesChartCardState extends State<SalesChartCard> {
  bool _months = false;

  void _show(bool months) {
    if (months == _months) return;
    HapticFeedback.selectionClick();
    setState(() => _months = months);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final total = (_months ? widget.months : widget.week).fold(0.0, (sum, e) => sum + e.$2);
    final quick = DashboardMotion.of(context, DashboardMotion.quick);

    Widget segment(String label, bool months) {
      final on = _months == months;
      return GestureDetector(
        onTap: () => _show(months),
        child: AnimatedContainer(
          duration: quick,
          padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space1Half),
          decoration: BoxDecoration(
            color: on ? AppColors.bgDefault : Colors.transparent,
            borderRadius: UIRadius.pill,
            boxShadow: on ? const [BoxShadow(color: Color(0x1A000000), blurRadius: 3, offset: Offset(0, 1))] : null,
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: on ? AppColors.primary : AppColors.fgMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHeader(
            icon: Icons.bar_chart_rounded,
            tone: SmartTone.brand,
            title: l.salesDashSalesTitle,
            subtitle: _months
                ? l.salesDashTotalInMonths(compactMoney(total))
                : l.salesDashTotalInDays(compactMoney(total)),
            trailing: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(color: AppColors.bgMuted, borderRadius: UIRadius.pill),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [segment(l.salesDashWeekShort, false), segment(l.salesDashSixMonthsShort, true)],
              ),
            ),
          ),
          const SizedBox(height: UISpace.space4),
          AnimatedSize(
            duration: quick,
            curve: DashboardMotion.standard,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: quick,
              child: _months
                  ? _Rows(
                      key: const ValueKey('months'),
                      items: [for (final (m, v) in widget.months.reversed) (DateFormat.MMM(l.localeName).format(m), v)],
                    )
                  : _Rows(
                      key: const ValueKey('week'),
                      items: [
                        for (final (i, (d, v)) in widget.week.reversed.indexed)
                          (i == 0 ? l.salesDashToday : DateFormat.E(l.localeName).format(d), v),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One customer's purchases this month (or one salesperson's sales).
class SalesCustomerTotal {
  final String code;
  final String name;
  final double total;
  final int orders;

  /// Whose figures (a salesperson's id when it is one); null for a customer.
  final int? id;

  const SalesCustomerTotal({required this.code, required this.name, required this.total, required this.orders, this.id});
}

/// This month's biggest customers: the first [shown] as ranked rows, and More for the full list
/// on a page of its own.
class SalesTopCustomersCard extends StatelessWidget {
  final List<SalesCustomerTotal> customers;

  /// Every customer of the month, for the full list behind More.
  final List<SalesCustomerTotal> all;

  /// This month's sales, for each customer's share; 0 hides it.
  final double monthTotal;

  /// The card's title and line under it, and icon; the top customers' when null.
  final String? title;
  final String? subtitle;
  final IconData icon;

  /// What More opens; the full customer list when null.
  final VoidCallback? onMore;

  const SalesTopCustomersCard({
    super.key,
    required this.customers,
    this.all = const [],
    this.monthTotal = 0,
    this.title,
    this.subtitle,
    this.icon = Icons.emoji_events_outlined,
    this.onMore,
  });

  /// How many customers the card shows.
  static const int shown = 5;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final top = customers.isEmpty ? 0.0 : customers.first.total;

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHeader(
            icon: icon,
            tone: SmartTone.warning,
            title: title ?? l.salesDashTopCustomersTitle,
            subtitle: subtitle ?? l.salesDashTopCustomersBody,
          ),
          const SizedBox(height: UISpace.space4),
          if (customers.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: UISpace.space4),
              child: Center(child: BodySmall(l.salesDashNoSalesYet, color: AppColors.fgMuted)),
            )
          else
            for (final (i, customer) in customers.take(shown).indexed) ...[
              if (i > 0) const Divider(height: UISpace.space5, thickness: 1, color: AppColors.borderDefault),
              TopCustomerRow(rank: i, customer: customer, top: top, monthTotal: monthTotal),
            ],
          if (customers.isNotEmpty) ...[
            const SizedBox(height: UISpace.space3),
            Material(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap:
                    onMore ??
                    () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => TopCustomersPage(customers: all.isEmpty ? customers : all, monthTotal: monthTotal),
                      ),
                    ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: UISpace.space2Half),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      LabelBold(
                        all.length > customers.length ? l.salesDashMoreCount(all.length) : l.salesDashMore,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: UISpace.space1),
                      const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One ranked customer: gold, silver and bronze for the first three, initials with the rank, the
/// name and amount, code and orders with the share of the month, and a bar against the biggest.
class TopCustomerRow extends StatelessWidget {
  /// 0 for the first.
  final int rank;
  final SalesCustomerTotal customer;

  /// The biggest customer's total, for the bar.
  final double top;
  final double monthTotal;

  const TopCustomerRow({super.key, required this.rank, required this.customer, required this.top, this.monthTotal = 0});

  static const _medals = [
    (Color(0xFFF5B301), Color(0xFFFFF6D6)),
    (Color(0xFF8B95A3), Color(0xFFEEF0F3)),
    (Color(0xFFC77B3A), Color(0xFFFBEBDD)),
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final i = rank;
    final medal = i < 3 ? _medals[i] : null;

    return Row(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: medal?.$2 ?? AppColors.bgMuted, shape: BoxShape.circle),
              child: Text(
                _initials(customer.name),
                style: text.labelLarge?.copyWith(color: medal?.$1 ?? AppColors.fgSoft, fontWeight: FontWeight.w800),
              ),
            ),
            Positioned(
              right: -3,
              bottom: -3,
              child: Container(
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                padding: const EdgeInsets.symmetric(horizontal: 3),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: medal?.$1 ?? AppColors.fgMuted,
                  borderRadius: UIRadius.pill,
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
                  _fullOnTap(
                    customer.total,
                    label: customer.name,
                    LabelBold(compactMoney(customer.total), color: AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Expanded(
                    child: Caption(
                      [if (customer.code.isNotEmpty) customer.code, l.salesDashOrderCount(customer.orders)].join(' · '),
                      color: AppColors.fgMuted,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (monthTotal > 0)
                    CaptionSmall(l.salesDashShare((customer.total / monthTotal * 100).round()), color: AppColors.fgMuted),
                ],
              ),
              const SizedBox(height: UISpace.space1Half),
              AnimatedProgressBarWidget(
                value: top == 0 ? 0.0 : customer.total / top,
                activeColor: medal?.$1 ?? AppColors.primary,
                trackColor: AppColors.bgMuted,
              ),
            ],
          ),
        ),
      ],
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

/// Every customer who bought this month, ranked by what they bought, on a page of its own.
class TopCustomersPage extends StatelessWidget {
  final List<SalesCustomerTotal> customers;
  final double monthTotal;

  const TopCustomersPage({super.key, required this.customers, this.monthTotal = 0});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final top = customers.isEmpty ? 0.0 : customers.first.total;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: PrimaryAppBarWidget(title: l.salesDashTopCustomersTitle),
      body: ListView.separated(
        padding: EdgeInsets.fromLTRB(
          UISpace.paddingM,
          UISpace.space4,
          UISpace.paddingM,
          MediaQuery.paddingOf(context).bottom + UISpace.space6,
        ),
        itemCount: customers.length + 1,
        separatorBuilder: (_, i) => SizedBox(height: i == 0 ? UISpace.space3 : UISpace.space2Half),
        itemBuilder: (context, i) {
          if (i == 0) {
            return Caption(
              '${l.salesDashTopCustomersBody} · ${l.customersTotal(customers.length)} · ${compactMoney(monthTotal)}',
              color: AppColors.fgMuted,
            );
          }
          return SoftCard(
            padding: const EdgeInsets.all(UISpace.space3),
            child: TopCustomerRow(rank: i - 1, customer: customers[i - 1], top: top, monthTotal: monthTotal),
          );
        },
      ),
    );
  }
}
