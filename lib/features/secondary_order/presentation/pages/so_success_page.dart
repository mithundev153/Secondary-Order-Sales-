import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/routes/app_routes.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/date_time_helper.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:secondary_sales/features/secondary_order/presentation/widgets/so_widgets.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// The order is placed (or saved on the phone while offline): the gradient header with a tick, the
/// order number and status, and what the order is worth; then the outlet with the order and
/// delivery dates and a way into the order's details. Back goes to the dashboard; the footer offers
/// another order for the same outlet.
class SoSuccessPage extends StatelessWidget {
  final SecondaryOrder order;

  const SoSuccessPage({super.key, required this.order});

  void _toDashboard(BuildContext context) =>
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.dashboard, (route) => false);

  void _anotherOrder(BuildContext context) => Navigator.of(context).pushNamedAndRemoveUntil(
    AppRoutes.soProducts,
    (route) => route.settings.name == AppRoutes.dashboard || route.isFirst,
    arguments: order.outlet,
  );

  void _openDetails(BuildContext context) {
    if (order.status == SecondaryOrderStatus.savedOnPhone) {
      AppSnackBar.showWarning(context: context, message: AppLocalizations.of(context)!.soDetailsAfterSync);
      return;
    }
    Navigator.of(context).pushNamed(AppRoutes.soDetail, arguments: order.id);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _toDashboard(context);
      },
      child: DetailHeroScaffold(
        bar: (layout) => DetailHeroBar(
          title: l.soConfirmedTitle,
          subtitle: order.outlet.name,
          gutter: layout.gutter,
          maxContentWidth: layout.maxContentWidth,
          onBack: () => _toDashboard(context),
        ),
        hero: (layout) => SoConfirmHero(
          order: order,
          gutter: layout.gutter,
          overlap: layout.overlap,
          maxContentWidth: layout.maxContentWidth,
        ),
        cards: [
          SoOrderOutletCard(key: const ValueKey('outlet'), order: order, onViewDetails: () => _openDetails(context)),
        ],
        footer: DetailStickyFooter(
          child: Row(
            children: [
              Expanded(
                child: SecondaryButtonWidget(
                  text: l.soBackToDashboard,
                  size: ButtonSize.lg,
                  prefixIcon: const Icon(Icons.home_rounded, color: AppColors.primary, size: UISpace.iconS),
                  onPressed: () => _toDashboard(context),
                ),
              ),
              const SizedBox(width: UISpace.space3),
              Expanded(
                child: PrimaryButtonWidget(
                  text: l.soAnotherOrder,
                  size: ButtonSize.lg,
                  prefixIcon: const Icon(Icons.add_rounded, color: AppColors.fgInverse, size: UISpace.iconS),
                  onPressed: () => _anotherOrder(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The confirmed order on the hero gradient: a tick, "Order placed" (or "Saved on this phone"), the
/// number and status as chips, then the order value with the products and quantity beside it.
class SoConfirmHero extends StatelessWidget {
  final SecondaryOrder order;
  final double gutter;
  final double overlap;
  final double maxContentWidth;

  const SoConfirmHero({
    super.key,
    required this.order,
    required this.gutter,
    required this.overlap,
    required this.maxContentWidth,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    const onDark = AppColors.fgInverse;
    final pending = order.status == SecondaryOrderStatus.savedOnPhone;
    final (status, _) = soStatusLabel(l, order.status);

    return CustomPaint(
      painter: const DetailHeroGradientPainter(),
      child: Padding(
        padding: EdgeInsets.fromLTRB(gutter, DetailHeroBar.extentOf(context), gutter, overlap + UISpace.space4),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: UISpace.space2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: UISpace.space16,
                      height: UISpace.space16,
                      decoration: BoxDecoration(
                        color: pending ? AppColors.warning700 : AppColors.success700,
                        shape: BoxShape.circle,
                        border: Border.all(color: onDark.withValues(alpha: 0.18), width: UISpace.space1Half),
                      ),
                      child: Icon(
                        pending ? Icons.cloud_upload_outlined : Icons.check_rounded,
                        color: onDark,
                        size: UISpace.iconL,
                      ),
                    ),
                    const SizedBox(width: UISpace.space3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          HeadlineSmall(pending ? l.soSavedOnPhoneTitle : l.soSuccessTitle, color: onDark, maxLines: 3),
                          const SizedBox(height: UISpace.space2),
                          Wrap(
                            spacing: UISpace.space1Half,
                            runSpacing: UISpace.space1Half,
                            children: [
                              _HeroChip(child: Caption(order.number, color: onDark)),
                              _HeroChip(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(soStatusIcon(order.status), size: UISpace.iconXs, color: onDark),
                                    const SizedBox(width: UISpace.space1),
                                    CaptionBold(pending ? l.soSendsWhenOnline : status, color: onDark),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: UISpace.space5),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Overline(l.soOrderValue, color: AppColors.brand100),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: DisplayLarge(money(order.net), color: onDark, maxLines: 1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: UISpace.space3),
                    Padding(
                      padding: const EdgeInsets.only(bottom: UISpace.space1),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Caption(l.soProductCount(order.lineCount), color: onDark.withValues(alpha: 0.85)),
                          Caption(l.soQtyTotal(qtyText(order.totalQty)), color: onDark.withValues(alpha: 0.85)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  final Widget child;

  const _HeroChip({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space2Half, vertical: UISpace.space1),
      decoration: BoxDecoration(color: AppColors.fgInverse.withValues(alpha: 0.16), borderRadius: UIRadius.pill),
      child: child,
    );
  }
}

/// The outlet the order is for — initials, name, code and market — the order and delivery dates,
/// payment, and "View order details".
class SoOrderOutletCard extends StatelessWidget {
  final SecondaryOrder order;
  final VoidCallback? onViewDetails;

  const SoOrderOutletCard({super.key, required this.order, this.onViewDetails});

  static String _initials(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final letters = words.take(2).map((w) => w[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  static String _relative(AppLocalizations l, DateTime day) {
    final now = DateTime.now();
    final days = DateTime(day.year, day.month, day.day).difference(DateTime(now.year, now.month, now.day)).inDays;
    if (days == 0) return l.soToday;
    if (days == 1) return l.soTomorrow;
    if (days > 1) return l.soInDays(days);
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final outlet = order.outlet;
    final view = onViewDetails;

    return DashboardSectionCard(
      elevated: true,
      spacing: UISpace.space3,
      children: [
        Row(
          children: [
            Container(
              width: UISpace.space12,
              height: UISpace.space12,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: AppColors.primarySoft, borderRadius: UIRadius.lg),
              child: LabelBold(_initials(outlet.name), color: AppColors.primary),
            ),
            const SizedBox(width: UISpace.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LabelBold(outlet.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Caption(
                    [outlet.market, outlet.code].where((part) => part.isNotEmpty).join(' · '),
                    color: AppColors.fgMuted,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: UISpace.space2),
            DashboardTag.tone(text: paymentLabel(l, order.payment).toUpperCase(), tone: DashboardTone.brand),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(UISpace.space3),
          decoration: const BoxDecoration(color: AppColors.bgMuted, borderRadius: UIRadius.lg),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Overline(l.soOrdered, color: AppColors.fgMuted),
                    LabelBold(DateTimeHelper.toDate(date: order.date)),
                    Caption(DateTimeHelper.toDate(date: order.date, format: 'h:mm a'), color: AppColors.fgMuted),
                  ],
                ),
              ),
              Container(
                width: UISpace.space8,
                height: UISpace.space8,
                decoration: const BoxDecoration(color: AppColors.bgDefault, shape: BoxShape.circle),
                child: const Icon(Icons.local_shipping_outlined, color: AppColors.primary, size: UISpace.iconSm),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Overline(l.soExpDelivery, color: AppColors.primary),
                    LabelBold(DateTimeHelper.toDate(date: order.deliveryDate)),
                    Caption(_relative(l, order.deliveryDate), color: AppColors.fgMuted),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (order.discount > 0)
          DetailOfferNote(text: l.soOfferBanner(money(order.discount))),
        if (view != null)
          DashboardPressable(
            onTap: view,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: UISpace.space3),
              decoration: const BoxDecoration(color: AppColors.bgMuted, borderRadius: UIRadius.lg),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  LabelBold(l.soViewDetails, color: AppColors.primary),
                  const SizedBox(width: UISpace.space1),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.primary, size: UISpace.iconS),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
