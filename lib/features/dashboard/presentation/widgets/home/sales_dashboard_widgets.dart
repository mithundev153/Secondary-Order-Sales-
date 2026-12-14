import 'dart:math';

import 'package:flutter/material.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/sales_order_widgets.dart';
import 'package:gbserp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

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

    averageOrder = monthOrders == 0 ? 0 : monthTotal / monthOrders;

    // The last seven days, oldest first (today last).
    final today = DateTime(_now.year, _now.month, _now.day);
    for (var i = 6; i >= 0; i--) {
      final start = today.subtract(Duration(days: i));
      final end = start.add(const Duration(days: 1));
      final total = live
          .where((o) => !o.date.isBefore(start) && o.date.isBefore(end))
          .fold(0.0, (sum, o) => sum + o.total);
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
      final total = live
          .where((o) => !o.date.isBefore(start) && o.date.isBefore(end))
          .fold(0.0, (sum, o) => sum + o.total);
      months.add((start, total));
    }
  }

  final DateTime _now;
  late final double monthTotal;
  late final int monthOrders;
  late final int monthCustomers;
  late final double lastMonthTotal;
  late final double averageOrder;
  final List<(DateTime, double)> months = [];
  final List<(DateTime, double)> week = [];
  late final List<SalesCustomerTotal> topCustomers;

  /// This month against last, e.g. +12.5 (%); null without last month.
  double? get change => lastMonthTotal == 0 ? null : (monthTotal - lastMonthTotal) / lastMonthTotal * 100;
}

/// This month's sales on the brand gradient: the change on last month, orders and customers this
/// month, and the average order.
class SalesMonthHero extends StatelessWidget {
  final SalesDashboardStats stats;
  final bool loading;

  const SalesMonthHero({super.key, required this.stats, this.loading = false});

  static const _radius = BorderRadius.all(Radius.circular(28));
  static const double _tileHeight = 62;
  static const double _figureHeight = 24;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final change = stats.change;
    final month = DateFormat.yMMMM(l.localeName).format(DateTime.now());

    // The three tiles are one size: a fixed height, the figure in a fixed-height line (scaled down only
    // if it still does not fit) and the label on one line under it.
    Widget figure(String label, String value) => Expanded(
      child: Container(
        height: _tileHeight,
        padding: const EdgeInsets.symmetric(horizontal: UISpace.space3),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: UIRadius.lg,
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: _figureHeight,
              width: double.infinity,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: TitleSmall(value, color: Colors.white, maxLines: 1),
              ),
            ),
            const SizedBox(height: 2),
            CaptionSmall(label, maxLines: 1, overflow: TextOverflow.ellipsis, color: Colors.white70),
          ],
        ),
      ),
    );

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
              right: -40,
              top: -50,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1), width: 22),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(UISpace.space5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Label(l.salesDashMonthValue(month), color: Colors.white70)),
                      if (change != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: UISpace.space2, vertical: UISpace.space0),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: UIRadius.pill,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                change >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: UISpace.space1),
                              CaptionBold(
                                '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)}%',
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: UISpace.space1),
                  AnimatedOpacity(
                    opacity: loading ? 0.5 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: HeadlineLarge(money(stats.monthTotal), color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: UISpace.space4),
                  Row(
                    children: [
                      figure(l.salesDashOrders, '${stats.monthOrders}'),
                      const SizedBox(width: UISpace.space2),
                      figure(l.salesDashCustomers, '${stats.monthCustomers}'),
                      const SizedBox(width: UISpace.space2),
                      figure(l.salesDashAvgOrder, compactMoney(stats.averageOrder)),
                    ],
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

/// One customer's purchases this month.
class SalesCustomerTotal {
  final String code;
  final String name;
  final double total;
  final int orders;

  const SalesCustomerTotal({required this.code, required this.name, required this.total, required this.orders});
}

/// The last seven days as bars, today in brand blue, with the week's total in the corner.
class SalesWeekCard extends StatelessWidget {
  final List<(DateTime, double)> days;

  const SalesWeekCard({super.key, required this.days});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final top = days.fold(0.0, (m, e) => max(m, e.$2));
    final total = days.fold(0.0, (sum, e) => sum + e.$2);
    final weekday = DateFormat.E(l.localeName);

    return SmartCard(
      icon: Icons.calendar_view_week_rounded,
      title: l.salesDashWeekTitle,
      subtitle: l.salesDashWeekBody(compactMoney(total)),
      child: SizedBox(
        height: 120,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (i, (day, value)) in days.indexed)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: UISpace.space1),
                  // The bar takes whatever height the labels leave, so a larger text size can't
                  // push the column past the card (it used to overflow by a pixel).
                  child: Column(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (value > 0) ...[
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: CaptionSmall(compactMoney(value), color: AppColors.fgMuted),
                              ),
                              const SizedBox(height: UISpace.space1),
                            ],
                            Flexible(
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: top == 0 ? 0 : value / top),
                                duration: Duration(milliseconds: 450 + i * 60),
                                curve: Curves.easeOutCubic,
                                builder: (context, t, _) => FractionallySizedBox(
                                  heightFactor: t.clamp(0.05, 1.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: i == days.length - 1 ? AppColors.primary : AppColors.brand100,
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(6),
                                        bottom: Radius.circular(2),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: UISpace.space1Half),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: i == days.length - 1
                            ? CaptionBold(l.salesDashToday, color: AppColors.primary)
                            : CaptionSmall(weekday.format(day), color: AppColors.fgMuted),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// This month's biggest customers: rank, name and code, orders and amount, with a bar showing each
/// against the biggest.
class SalesTopCustomersCard extends StatelessWidget {
  final List<SalesCustomerTotal> customers;

  const SalesTopCustomersCard({super.key, required this.customers});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final top = customers.isEmpty ? 0.0 : customers.first.total;

    return SmartCard(
      icon: Icons.emoji_events_outlined,
      iconTone: SmartTone.warning,
      title: l.salesDashTopCustomersTitle,
      subtitle: l.salesDashTopCustomersBody,
      child: customers.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: UISpace.space3),
              child: Center(child: BodySmall(l.salesDashNoSalesYet, color: AppColors.fgMuted)),
            )
          : Column(
              children: [
                for (final (i, customer) in customers.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : UISpace.space3),
                    child: Row(
                      children: [
                        Container(
                          width: UISpace.space8,
                          height: UISpace.space8,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: i == 0 ? AppColors.warning50 : AppColors.bgMuted,
                            shape: BoxShape.circle,
                          ),
                          child: CaptionBold('${i + 1}', color: i == 0 ? AppColors.warning700 : AppColors.fgSoft),
                        ),
                        const SizedBox(width: UISpace.space3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: LabelBold(customer.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                                  ),
                                  const SizedBox(width: UISpace.space2),
                                  LabelBold(compactMoney(customer.total), color: AppColors.primary),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Caption(
                                '${customer.code} · ${l.salesDashOrderCount(customer.orders)}',
                                color: AppColors.fgMuted,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: UISpace.space1),
                              AnimatedProgressBarWidget(
                                value: top == 0 ? 0.0 : customer.total / top,
                                activeColor: i == 0 ? AppColors.warning : AppColors.primary,
                                trackColor: AppColors.bgMuted,
                              ),
                            ],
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

/// Sales per month for the last six months, as raised bars; this month in brand blue.
class SalesTrendCard extends StatelessWidget {
  final List<(DateTime, double)> months;

  const SalesTrendCard({super.key, required this.months});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final top = months.fold(0.0, (m, e) => max(m, e.$2));
    final label = DateFormat.MMM(l.localeName);

    String short(double value) =>
        value >= 100000 ? '${(value / 100000).toStringAsFixed(1)}L' : '${(value / 1000).toStringAsFixed(0)}k';

    return SmartCard(
      icon: Icons.bar_chart_rounded,
      title: l.salesDashTrendTitle,
      subtitle: l.salesDashTrendBody,
      child: SizedBox(
        height: 150,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (i, (month, total)) in months.indexed)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: UISpace.space1Half),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      CaptionBold(total == 0 ? '–' : short(total), color: AppColors.fgMuted),
                      const SizedBox(height: UISpace.space1),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: top == 0 ? 0 : total / top),
                        duration: Duration(milliseconds: 500 + i * 80),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => Container(
                          height: max(6.0, 96 * value),
                          decoration: BoxDecoration(
                            gradient: Smart3D.surface(
                              i == months.length - 1 ? AppColors.primary : AppColors.brand300,
                              strength: 1.4,
                            ),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(8),
                              bottom: Radius.circular(3),
                            ),
                            boxShadow: i == months.length - 1
                                ? Smart3D.glow(AppColors.primary, alpha: 0.25, blur: 10)
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: UISpace.space1Half),
                      i == months.length - 1
                          ? CaptionBold(label.format(month), color: AppColors.primary)
                          : CaptionSmall(label.format(month), color: AppColors.fgMuted),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
