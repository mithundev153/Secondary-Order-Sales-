import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:primary_order/core/presentation/smart/smart.dart';
import 'package:primary_order/core/theme/app_colors.dart';
import 'package:primary_order/core/utils/ui_spacing.dart';
import 'package:primary_order/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:primary_order/features/secondary_order/presentation/widgets/so_widgets.dart';
import 'package:primary_order/l10n/app_localizations.dart';

/// The figures the dashboard shows, worked out from the orders list (no extra API).
class SoDashboardStats {
  SoDashboardStats(List<SecondaryOrder> orders, {DateTime? now}) : _now = now ?? DateTime.now() {
    final month = DateTime(_now.year, _now.month);
    final live = orders.where((o) => o.status != SecondaryOrderStatus.cancelled);
    final thisMonth = live.where((o) => !o.date.isBefore(month)).toList();
    monthTotal = thisMonth.fold(0.0, (sum, o) => sum + o.net);
    monthOrders = thisMonth.length;
    monthOutlets = thisMonth.map((o) => o.outlet.id).toSet().length;

    final lastMonthStart = DateTime(_now.year, _now.month - 1);
    final lastMonth = live.where((o) => !o.date.isBefore(lastMonthStart) && o.date.isBefore(month));
    lastMonthTotal = lastMonth.fold(0.0, (sum, o) => sum + o.net);

    awaitingValue = orders
        .where(
          (o) =>
              o.status == SecondaryOrderStatus.savedOnPhone ||
              o.status == SecondaryOrderStatus.placed ||
              o.status == SecondaryOrderStatus.confirmed,
        )
        .fold(0.0, (sum, o) => sum + o.net);

    // The last six months, oldest first.
    for (var i = 5; i >= 0; i--) {
      final start = DateTime(_now.year, _now.month - i);
      final end = DateTime(_now.year, _now.month - i + 1);
      final total = live.where((o) => !o.date.isBefore(start) && o.date.isBefore(end)).fold(0.0, (sum, o) => sum + o.net);
      months.add((start, total));
    }

    // What needs the user: orders still on the phone, confirmed orders due for delivery, and
    // orders cancelled in the last two weeks.
    final endOfToday = DateTime(_now.year, _now.month, _now.day + 1);
    final twoWeeks = _now.subtract(const Duration(days: 14));
    attention = [
      ...orders.where((o) => o.status == SecondaryOrderStatus.savedOnPhone),
      ...(orders.where((o) => o.status == SecondaryOrderStatus.confirmed && o.deliveryDate.isBefore(endOfToday)).toList()
        ..sort((a, b) => a.deliveryDate.compareTo(b.deliveryDate))),
      ...orders.where((o) => o.status == SecondaryOrderStatus.cancelled && o.date.isAfter(twoWeeks)),
    ];
  }

  final DateTime _now;
  late final double monthTotal;
  late final int monthOrders;
  late final int monthOutlets;
  late final double lastMonthTotal;
  late final double awaitingValue;
  final List<(DateTime, double)> months = [];
  late final List<SecondaryOrder> attention;

  /// This month against last, e.g. +12.5 (%); null without last month.
  double? get change => lastMonthTotal == 0 ? null : (monthTotal - lastMonthTotal) / lastMonthTotal * 100;
}

/// This month's sales on the brand gradient: the change on last month, orders and outlets this
/// month, and what is still on its way (saved, placed, confirmed).
class SoMonthHero extends StatelessWidget {
  final SoDashboardStats stats;
  final bool loading;

  const SoMonthHero({super.key, required this.stats, this.loading = false});

  static const _radius = BorderRadius.all(Radius.circular(28));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final change = stats.change;
    final month = DateFormat.yMMMM(l.localeName).format(DateTime.now());

    Widget figure(String label, String value) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space2Half),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: UIRadius.lg,
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: Colors.white)),
            ),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.labelSmall?.copyWith(color: Colors.white70)),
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
                      Expanded(
                        child: Text(l.soDashMonthValue(month), style: text.labelLarge?.copyWith(color: Colors.white70)),
                      ),
                      if (change != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: UISpace.space2, vertical: UISpace.space0),
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: UIRadius.pill),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                change >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: UISpace.space1),
                              Text(
                                '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)}%',
                                style: text.labelSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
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
                      child: Text(
                        money(stats.monthTotal),
                        style: text.displaySmall?.copyWith(fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: UISpace.space4),
                  Row(
                    children: [
                      figure(l.soDashOrdersThisMonth, '${stats.monthOrders}'),
                      const SizedBox(width: UISpace.space2),
                      figure(l.soDashOutlets, '${stats.monthOutlets}'),
                      const SizedBox(width: UISpace.space2),
                      figure(l.soDashOnTheWay, money(stats.awaitingValue)),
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

/// Orders that need the user: saved on the phone, confirmed and due for delivery, recently
/// cancelled. A tap opens the order. Nothing waiting → a calm "all clear".
class SoAttentionCard extends StatelessWidget {
  final List<SecondaryOrder> orders;
  final ValueChanged<SecondaryOrder> onOpen;

  const SoAttentionCard({super.key, required this.orders, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final shown = orders.take(4).toList();

    return SmartCard(
      icon: Icons.notifications_active_outlined,
      iconTone: orders.isEmpty ? SmartTone.success : SmartTone.warning,
      title: l.soDashAttentionTitle,
      subtitle: orders.isEmpty ? l.soDashAttentionClear : l.soDashAttentionCount(orders.length),
      padding: EdgeInsets.fromLTRB(
        UISpace.paddingM,
        UISpace.paddingM,
        UISpace.paddingM,
        orders.isEmpty ? UISpace.paddingM : UISpace.space2,
      ),
      child: orders.isEmpty
          ? null
          : Column(
              children: [
                for (final (i, order) in shown.indexed)
                  () {
                    final (_, tone) = soStatusLabel(l, order.status);
                    final hint = switch (order.status) {
                      SecondaryOrderStatus.savedOnPhone => l.soDashSaved,
                      SecondaryOrderStatus.confirmed => l.soDashToDeliver,
                      _ => l.soDashCancelledSeeWhy,
                    };
                    return InkWell(
                      borderRadius: UIRadius.md,
                      onTap: () => onOpen(order),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: UISpace.space3),
                        decoration: BoxDecoration(
                          border: i < shown.length - 1 ? const Border(bottom: BorderSide(color: AppColors.borderDefault)) : null,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                gradient: Smart3D.surface(tone.soft, strength: 2),
                                borderRadius: UIRadius.md,
                              ),
                              child: Icon(soStatusIcon(order.status), size: 18, color: tone.strong),
                            ),
                            const SizedBox(width: UISpace.space3),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    order.outlet.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.fgDefault),
                                  ),
                                  Text(hint, style: text.bodySmall?.copyWith(color: tone.ink)),
                                ],
                              ),
                            ),
                            Text(
                              money(order.net),
                              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault),
                            ),
                            const Icon(Icons.chevron_right_rounded, color: AppColors.fgMuted),
                          ],
                        ),
                      ),
                    );
                  }(),
              ],
            ),
    );
  }
}

/// Sales per month for the last six months, as raised bars; this month in brand blue.
class SoTrendCard extends StatelessWidget {
  final List<(DateTime, double)> months;

  const SoTrendCard({super.key, required this.months});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final top = months.fold(0.0, (m, e) => max(m, e.$2));
    final label = DateFormat.MMM(l.localeName);

    String short(double value) =>
        value >= 100000 ? '${(value / 100000).toStringAsFixed(1)}L' : '${(value / 1000).toStringAsFixed(0)}k';

    return SmartCard(
      icon: Icons.bar_chart_rounded,
      title: l.soDashTrendTitle,
      subtitle: l.soDashTrendBody,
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
                      Text(
                        total == 0 ? '–' : short(total),
                        style: text.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.fgMuted),
                      ),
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
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(8), bottom: Radius.circular(3)),
                            boxShadow: i == months.length - 1 ? Smart3D.glow(AppColors.primary, alpha: 0.25, blur: 10) : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: UISpace.space1Half),
                      Text(
                        label.format(month),
                        style: text.labelSmall?.copyWith(
                          color: i == months.length - 1 ? AppColors.primary : AppColors.fgMuted,
                          fontWeight: i == months.length - 1 ? FontWeight.w800 : FontWeight.w500,
                        ),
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
