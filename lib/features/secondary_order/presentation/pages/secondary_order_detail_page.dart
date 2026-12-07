import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:secondary_sales/core/di/service_locator.dart';
import 'package:secondary_sales/core/error/error_text.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/asset_icons.dart';
import 'package:secondary_sales/core/utils/date_time_helper.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:secondary_sales/features/secondary_order/presentation/cubit/secondary_order_detail_cubit.dart';
import 'package:secondary_sales/features/secondary_order/presentation/widgets/so_widgets.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// One secondary order, in the detail design: the gradient header with its status, what it comes
/// to and the outlet; then where it stands (a timeline — placed, confirmed, delivered, or cancelled
/// with why), the items with their offers, the payment summary, the note, the outlet's contacts and
/// the order's particulars. While the distributor hasn't confirmed it, "Cancel order" is pinned to
/// the bottom.
///
/// Pops `true` when its status changed here, so the list reloads.
class SecondaryOrderDetailPage extends StatefulWidget {
  final int orderId;

  const SecondaryOrderDetailPage({super.key, required this.orderId});

  @override
  State<SecondaryOrderDetailPage> createState() => _SecondaryOrderDetailPageState();
}

class _SecondaryOrderDetailPageState extends State<SecondaryOrderDetailPage> {
  late final SecondaryOrderDetailCubit _cubit = sl<SecondaryOrderDetailCubit>()..load(widget.orderId);
  bool _changed = false;

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  void _back() => Navigator.of(context).pop(_changed);

  Future<void> _cancel(SecondaryOrderDetail detail) async {
    final l = AppLocalizations.of(context)!;
    final sure = await ConfirmActionDialog.show(
      context: context,
      icon: Icons.cancel_outlined,
      title: l.soCancelTitle,
      message: l.soCancelMessage(detail.order.number),
      confirmText: l.soCancelConfirm,
      discardText: l.soKeepOrder,
      accentColor: AppColors.danger,
    );
    if (!(sure ?? false)) return;

    final failure = await _cubit.cancel();
    if (!mounted) return;
    if (failure != null) {
      await AppErrorDialog.show(context: context, message: ErrorText.ofFailure(l, failure));
    } else {
      _changed = true;
      AppSnackBar.showSuccess(context: context, message: l.soCancelled);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: BlocBuilder<SecondaryOrderDetailCubit, SecondaryOrderDetailState>(
        bloc: _cubit,
        builder: (context, state) => switch ((state.detail, state.failure)) {
          (null, final failure?) => DetailPlainScaffold(
            title: l.soDetailTitle,
            body: DetailErrorView(
              message: ErrorText.ofFailure(l, failure),
              onRetry: () => _cubit.load(widget.orderId),
            ),
          ),
          (null, _) => DetailPlainScaffold.loading(title: l.soDetailTitle),
          (final SecondaryOrderDetail detail, _) => _loaded(l, detail, state.cancelling),
        },
      ),
    );
  }

  Widget _loaded(AppLocalizations l, SecondaryOrderDetail detail, bool cancelling) {
    final order = detail.order;
    final outlet = order.outlet;
    final cancelled = order.status == SecondaryOrderStatus.cancelled;
    final cancellable = order.status == SecondaryOrderStatus.placed || order.status == SecondaryOrderStatus.savedOnPhone;
    final painter = cancelled ? const DetailHeroGradientPainter.danger() : const DetailHeroGradientPainter();
    final (status, tone) = soStatusLabel(l, order.status);
    final productDiscount = detail.lines.fold(0.0, (sum, line) => sum + line.discount);
    final freeLines = detail.lines.where((line) => line.freeQty > 0).length;

    return DetailHeroScaffold(
      onRefresh: () => _cubit.load(widget.orderId),
      bar: (layout) => DetailHeroBar(
        title: order.number,
        subtitle: l.soDetailTitle,
        gutter: layout.gutter,
        maxContentWidth: layout.maxContentWidth,
        onBack: _back,
        painter: painter,
      ),
      hero: (layout) => DetailHero(
        overlap: layout.overlap,
        gutter: layout.gutter,
        maxContentWidth: layout.maxContentWidth,
        painter: painter,
        chips: [
          DetailHeroChip(label: status, icon: AssetIcons.receipt, fill: tone.soft, ink: tone.ink),
          DetailHeroChip(
            label: paymentLabel(l, order.payment),
            icon: AssetIcons.tag,
            fill: AppColors.bgMuted,
            ink: AppColors.fgSoft,
          ),
        ],
        amount: DetailHeroAmount(
          label: l.soNetPayable,
          amount: order.net,
          format: money,
          date: order.date,
          struck: cancelled,
        ),
        breakdown: DetailHeroBreakdown(
          figures: [
            DetailHeroFigure(label: l.soGross, value: money(order.gross)),
            if (order.discount > 0) DetailHeroFigure(label: l.soDiscountTotal, value: '− ${money(order.discount)}'),
          ],
        ),
        party: DetailHeroPartyCard(
          icon: AssetIcons.store,
          name: outlet.name,
          subtitle: [outlet.code, outlet.market].where((part) => part.isNotEmpty).join(' · '),
        ),
      ),
      cards: [
        _Timeline(key: const ValueKey('timeline'), detail: detail),
        DashboardSectionCard(
          key: const ValueKey('items'),
          title: l.soItems,
          trailingText: [
            l.soProductCount(detail.lines.length),
            if (freeLines > 0) l.soFreeCount(freeLines),
          ].join(' · '),
          spacing: UISpace.space2Half,
          children: [
            DetailUnitChips.totals([for (final line in detail.lines) (line.qty, line.packName)]),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < detail.lines.length; i++)
                  _LineTile(line: detail.lines[i], isFirst: i == 0, isLast: i == detail.lines.length - 1),
              ],
            ),
          ],
        ),
        DetailPaymentSummaryCard(
          key: const ValueKey('summary'),
          title: l.soPaymentSummary,
          rows: [
            DetailSummaryRow(
              label: l.soItemsSubtotal,
              note: l.soProductCount(detail.lines.length),
              value: money(order.gross),
            ),
            if (productDiscount > 0)
              DetailSummaryRow(
                label: l.soProductDiscount,
                value: '− ${money(productDiscount)}',
                valueColor: AppColors.success700,
              ),
            if (detail.invoiceDiscount > 0)
              DetailSummaryRow(
                label: l.soInvoiceDiscountPlain,
                value: '− ${money(detail.invoiceDiscount)}',
                valueColor: AppColors.success700,
              ),
          ],
          totalLabel: l.soNetPayable,
          total: money(order.net),
          note: order.discount > 0 ? DetailOfferNote(text: l.soOfferBanner(money(order.discount))) : null,
        ),
        if (order.note.isNotEmpty) DetailNoteCard(key: const ValueKey('note'), title: l.soNoteTitle, note: order.note),
        DetailContactsCard(
          key: const ValueKey('contacts'),
          title: l.soOutletAndTeam,
          rows: [
            if (outlet.owner.isNotEmpty)
              DetailContactRow(avatar: DetailInitialsAvatar(name: outlet.owner), label: l.soOwner, value: outlet.owner),
            if (outlet.phone.isNotEmpty)
              DetailContactRow(
                avatar: const DetailIconAvatar(icon: AssetIcons.phone, fill: AppColors.brand50, ink: AppColors.primary),
                label: l.soOutletPhone,
                value: outlet.phone,
              ),
            if (DetailContactsCard.oneLine(outlet.address).isNotEmpty)
              DetailContactRow(
                avatar: const DetailIconAvatar(icon: AssetIcons.mapPin, fill: AppColors.bgMuted, ink: AppColors.fgSoft),
                label: l.soAddress,
                value: DetailContactsCard.oneLine(outlet.address),
              ),
          ],
        ),
        DetailInfoCard(
          key: const ValueKey('info'),
          rows: [
            (l.soOrderNumber, order.number),
            (l.soOrderDate, DateTimeHelper.toDate(date: order.date)),
            (l.soDeliveryDate, DateTimeHelper.toDate(date: order.deliveryDate)),
            if (outlet.market.isNotEmpty) (l.soMarket, outlet.market),
            (l.soPaymentTitle, paymentLabel(l, order.payment)),
          ],
        ),
      ],
      footer: cancellable
          ? DetailStickyFooter(
              child: DangerButtonWidget(
                text: l.soCancelConfirm,
                width: double.infinity,
                size: ButtonSize.lg,
                isLoading: cancelling,
                onPressed: () => _cancel(detail),
              ),
            )
          : null,
    );
  }
}

/// One line of a placed order: product, code, quantity × price and what it comes to, with the
/// offer's discount (the price before it struck through) or the free pieces it earned.
class _LineTile extends StatelessWidget {
  final SecondaryOrderLine line;
  final bool isFirst;
  final bool isLast;

  const _LineTile({required this.line, required this.isFirst, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return DetailLineTile(
      thumb: const DetailProductThumb(),
      name: line.productName,
      meta: DetailProductMeta(code: line.productCode),
      strip: DetailPriceStrip(
        quantity: '${qtyText(line.qty)} ${line.packName}',
        rate: '× ${money(line.unitPrice)}',
        total: money(line.net),
        footer: line.discount > 0
            ? Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: DetailDiscountBadge(text: money(line.discount)),
                    ),
                  ),
                  const SizedBox(width: UISpace.space2),
                  Caption(
                    money(line.gross),
                    color: AppColors.warning700,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: AppColors.warning700,
                  ),
                ],
              )
            : line.freeQty > 0
            ? Align(
                alignment: Alignment.centerLeft,
                child: DashboardTag(
                  text: l.soFreeGot(qtyText(line.freeQty)),
                  background: AppColors.tradeOfferBg,
                  ink: AppColors.warning700,
                  size: DashboardTagSize.small,
                ),
              )
            : null,
      ),
      isFirst: isFirst,
      isLast: isLast,
    );
  }
}

/// Where the order stands: saved on the phone (if it was), placed, then confirmed and delivered —
/// or cancelled, with why.
class _Timeline extends StatelessWidget {
  final SecondaryOrderDetail detail;

  const _Timeline({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final format = DateFormat.MMMd(l.localeName).add_jm();
    final cancelled = detail.order.status == SecondaryOrderStatus.cancelled;
    final offline = detail.eventOf(SecondaryOrderStatus.savedOnPhone) != null;

    final steps = <(SecondaryOrderStatus, String)>[
      if (offline) (SecondaryOrderStatus.savedOnPhone, l.soStatusSaved),
      (SecondaryOrderStatus.placed, l.soStatusPlaced),
      if (cancelled)
        (SecondaryOrderStatus.cancelled, l.soStatusCancelled)
      else ...[
        (SecondaryOrderStatus.confirmed, l.soStatusConfirmed),
        (SecondaryOrderStatus.delivered, l.soStatusDelivered),
      ],
    ];

    return DashboardSectionCard(
      title: l.soTimelineTitle,
      elevated: true,
      spacing: UISpace.space3,
      children: [
        Column(
          children: [
            for (final (i, (status, label)) in steps.indexed)
              _Step(
                label: label,
                event: detail.eventOf(status),
                tone: soStatusLabel(l, status).$2,
                last: i == steps.length - 1,
                waitingText: i == 0 ? '' : l.soStepWaiting,
                format: format,
              ),
          ],
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  final String label;
  final SecondaryOrderEvent? event;
  final SmartTone tone;
  final bool last;
  final String waitingText;
  final DateFormat format;

  const _Step({
    required this.label,
    required this.event,
    required this.tone,
    required this.last,
    required this.waitingText,
    required this.format,
  });

  @override
  Widget build(BuildContext context) {
    final done = event != null;
    final color = done ? tone.strong : AppColors.borderStrong;
    final details = [
      if (event != null) format.format(event!.at),
      if (event != null && event!.by.isNotEmpty) event!.by,
    ].join(' · ');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    gradient: done ? Smart3D.surface(color) : null,
                    color: done ? null : AppColors.bgMuted,
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2),
                    boxShadow: done ? Smart3D.glow(color, alpha: 0.3, blur: 8) : null,
                  ),
                  child: done ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: UISpace.space1),
                      color: done ? color : AppColors.borderDefault,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: UISpace.space3),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : UISpace.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LabelBold(label, color: done ? AppColors.fgDefault : AppColors.fgMuted),
                  if (details.isNotEmpty || waitingText.isNotEmpty)
                    Caption(done ? details : waitingText, color: AppColors.fgMuted),
                  if (event != null && event!.note.isNotEmpty) ...[
                    const SizedBox(height: UISpace.space1Half),
                    Container(
                      padding: const EdgeInsets.all(UISpace.space2Half),
                      decoration: BoxDecoration(color: tone.soft, borderRadius: UIRadius.md),
                      child: BodySmall(event!.note, color: tone.ink),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
