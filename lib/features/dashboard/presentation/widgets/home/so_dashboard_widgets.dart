import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:secondary_sales/features/secondary_order/presentation/widgets/so_widgets.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// Money in a few characters for a small tile: ৳950, ৳12.5k, ৳3.2L.
String compactMoney(double amount) {
  String trim(double v) => v.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
  if (amount >= 100000) return '৳${trim(amount / 100000)}L';
  if (amount >= 1000) return '৳${trim(amount / 1000)}k';
  return '৳${amount.toStringAsFixed(0)}';
}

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
      final total = live
          .where((o) => !o.date.isBefore(start) && o.date.isBefore(end))
          .fold(0.0, (sum, o) => sum + o.net);
      months.add((start, total));
    }

    // What needs the user: orders still on the phone, confirmed orders due for delivery, and
    // orders cancelled in the last two weeks.
    final endOfToday = DateTime(_now.year, _now.month, _now.day + 1);
    final twoWeeks = _now.subtract(const Duration(days: 14));
    attention = [
      ...orders.where((o) => o.status == SecondaryOrderStatus.savedOnPhone),
      ...(orders
          .where((o) => o.status == SecondaryOrderStatus.confirmed && o.deliveryDate.isBefore(endOfToday))
          .toList()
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
                      Expanded(child: Label(l.soDashMonthValue(month), color: Colors.white70)),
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
                      figure(l.soDashOrdersThisMonth, '${stats.monthOrders}'),
                      const SizedBox(width: UISpace.space2),
                      figure(l.soDashOutlets, '${stats.monthOutlets}'),
                      const SizedBox(width: UISpace.space2),
                      figure(l.soDashOnTheWay, compactMoney(stats.awaitingValue)),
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
                    return DashboardPressable(
                      onTap: () => onOpen(order),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: UISpace.space3),
                        decoration: BoxDecoration(
                          border: i < shown.length - 1
                              ? const Border(bottom: BorderSide(color: AppColors.borderDefault))
                              : null,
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
                                  LabelBold(order.outlet.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                                  Caption(hint, color: tone.ink),
                                ],
                              ),
                            ),
                            LabelBold(money(order.net)),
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
