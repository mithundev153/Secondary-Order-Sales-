import 'package:flutter/material.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/routes/app_routes.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/asset_icons.dart';
import 'package:gbserp/core/utils/date_time_helper.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/sales_order_widgets.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// The order is saved: sent for sales approval, kept as a draft, or saved on the phone while
/// offline. The gradient header says which, with the order number, status and amount; then the
/// customer and the order's status bar, and a way into the order. Back goes to the dashboard; the
/// footer offers another order for the same customer.
class SalesOrderConfirmPage extends StatelessWidget {
  final SalesOrder order;

  const SalesOrderConfirmPage({super.key, required this.order});

  void _toDashboard(BuildContext context) =>
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.dashboard, (route) => false);

  void _openDetails(BuildContext context) {
    if (order.savedOnPhone) {
      AppSnackBar.showWarning(context: context, message: AppLocalizations.of(context)!.salesDetailsAfterSync);
      return;
    }
    Navigator.of(context).pushNamed(AppRoutes.salesOrderDetail, arguments: order.id);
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
          title: order.status == SalesOrderStatus.draft ? l.salesDraftSavedTitle : l.salesSentTitle,
          subtitle: order.customerName,
          gutter: layout.gutter,
          maxContentWidth: layout.maxContentWidth,
          onBack: () => _toDashboard(context),
        ),
        hero: (layout) => _ConfirmHero(
          order: order,
          gutter: layout.gutter,
          overlap: layout.overlap,
          maxContentWidth: layout.maxContentWidth,
        ),
        cards: [
          DashboardSectionCard(
            key: const ValueKey('order'),
            elevated: true,
            spacing: UISpace.space3,
            children: [
              Row(
                children: [
                  Container(
                    width: UISpace.space12,
                    height: UISpace.space12,
                    decoration: const BoxDecoration(color: AppColors.primarySoft, borderRadius: UIRadius.lg),
                    child: const Icon(Icons.business_rounded, color: AppColors.primary),
                  ),
                  const SizedBox(width: UISpace.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LabelBold(order.customerName, maxLines: 2, overflow: TextOverflow.ellipsis),
                        Caption('${order.customerCode} · ${order.typeName}', color: AppColors.fgMuted),
                      ],
                    ),
                  ),
                ],
              ),
              SalesStatusStepper(status: order.status),
              Container(
                padding: const EdgeInsets.all(UISpace.space3),
                decoration: const BoxDecoration(color: AppColors.bgMuted, borderRadius: UIRadius.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Overline(l.salesOrderDate, color: AppColors.fgMuted),
                          LabelBold(DateTimeHelper.toDate(date: order.date)),
                          Caption(DateTimeHelper.toDate(date: order.date, format: 'h:mm a'), color: AppColors.fgMuted),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Overline(l.salesOrderLines, color: AppColors.fgMuted),
                        LabelBold(l.salesProductCount(order.lineCount)),
                        Caption(l.salesQtyTotal(qtyText(order.totalQty)), color: AppColors.fgMuted),
                      ],
                    ),
                  ],
                ),
              ),
              DetailFooterNote(
                icon: AssetIcons.info,
                text: switch (order) {
                  _ when order.savedOnPhone => l.salesSavedOnPhoneBody,
                  _ when order.status == SalesOrderStatus.draft => l.salesDraftBody,
                  _ => l.salesSentBody,
                },
                iconColor: AppColors.primary,
              ),
              DashboardPressable(
                onTap: () => _openDetails(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: UISpace.space3),
                  decoration: const BoxDecoration(color: AppColors.bgMuted, borderRadius: UIRadius.lg),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      LabelBold(l.salesViewDetails, color: AppColors.primary),
                      const SizedBox(width: UISpace.space1),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.primary, size: UISpace.iconS),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
        footer: DetailStickyFooter(
          child: Row(
            children: [
              Expanded(
                child: SecondaryButtonWidget(
                  text: l.salesBackToDashboard,
                  size: ButtonSize.lg,
                  prefixIcon: const Icon(Icons.home_rounded, color: AppColors.primary, size: UISpace.iconS),
                  onPressed: () => _toDashboard(context),
                ),
              ),
              const SizedBox(width: UISpace.space3),
              Expanded(
                child: PrimaryButtonWidget(
                  text: l.salesAnotherOrder,
                  size: ButtonSize.lg,
                  prefixIcon: const Icon(Icons.add_rounded, color: AppColors.fgInverse, size: UISpace.iconS),
                  onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRoutes.salesCustomers,
                    (route) => route.settings.name == AppRoutes.dashboard || route.isFirst,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A tick (or an hourglass, a pencil, a cloud) on the hero gradient, what happened, the number and
/// status as chips, then the total amount due.
class _ConfirmHero extends StatelessWidget {
  final SalesOrder order;
  final double gutter;
  final double overlap;
  final double maxContentWidth;

  const _ConfirmHero({required this.order, required this.gutter, required this.overlap, required this.maxContentWidth});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    const onDark = AppColors.fgInverse;
    final (icon, fill, title) = switch (order) {
      _ when order.savedOnPhone => (Icons.cloud_upload_outlined, AppColors.warning700, l.salesSavedOnPhoneTitle),
      _ when order.status == SalesOrderStatus.draft => (Icons.edit_note_rounded, AppColors.brand700, l.salesDraftSavedTitle),
      _ => (Icons.send_rounded, AppColors.success700, l.salesSentTitle),
    };
    final (status, _) = salesStatusLabel(l, order.status);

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
                        color: fill,
                        shape: BoxShape.circle,
                        border: Border.all(color: onDark.withValues(alpha: 0.18), width: UISpace.space1Half),
                      ),
                      child: Icon(icon, color: onDark, size: UISpace.iconL),
                    ),
                    const SizedBox(width: UISpace.space3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          HeadlineSmall(title, color: onDark, maxLines: 3),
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
                                    Icon(salesStatusIcon(order.status), size: UISpace.iconXs, color: onDark),
                                    const SizedBox(width: UISpace.space1),
                                    CaptionBold(status, color: onDark),
                                  ],
                                ),
                              ),
                              if (order.causeCount > 0)
                                _HeroChip(child: CaptionBold(l.salesCausesChip(order.causeCount), color: onDark)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: UISpace.space5),
                Overline(l.salesTotalDue, color: AppColors.brand100),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: DisplayLarge(money(order.total, order.currency), color: onDark, maxLines: 1),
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
