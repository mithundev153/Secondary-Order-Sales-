import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:gbserp/core/common/domain/entities/document_report.dart';
import 'package:gbserp/core/di/service_locator.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/asset_icons.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/domain/pricing/sales_order_math.dart';
import 'package:gbserp/features/sales_order/presentation/cubit/sales_order_detail_cubit.dart';
import 'package:gbserp/features/sales_order/presentation/pages/sales_order_review_page.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/sales_order_widgets.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// One sales order, as the web's order page laid out for a phone: the gradient header with its
/// status and total amount due; the status bar (Draft › Sales Approval › Approved) with its
/// history; why it needs acceptance; the lines with how much has been delivered and invoiced; the
/// totals; the order's particulars with its documents and invoices; and the customer's contacts.
///
/// A draft can be sent for approval or cancelled from here, and an order waiting for approval can be
/// cancelled. Pops `true` when its status changed, so the list reloads.
class SalesOrderDetailPage extends StatefulWidget {
  final int orderId;

  const SalesOrderDetailPage({super.key, required this.orderId});

  @override
  State<SalesOrderDetailPage> createState() => _SalesOrderDetailPageState();
}

class _SalesOrderDetailPageState extends State<SalesOrderDetailPage> {
  late final SalesOrderDetailCubit _cubit = sl<SalesOrderDetailCubit>()..load(widget.orderId);
  bool _changed = false;

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  void _back() => Navigator.of(context).pop(_changed);

  Future<void> _submit(SalesOrderDetail detail) async {
    final l = AppLocalizations.of(context)!;
    final sure = await ConfirmActionDialog.show(
      context: context,
      icon: Icons.send_rounded,
      title: l.salesSubmitTitle,
      message: detail.causes.isEmpty ? l.salesSubmitMessage : l.salesSubmitWithCauses(detail.causes.length),
      confirmText: l.salesSubmit,
      discardText: l.cancel,
    );
    if (!(sure ?? false) || !mounted) return;
    await _after(await _cubit.submitDraft(), l.salesSubmitted);
  }

  Future<void> _cancel(SalesOrderDetail detail) async {
    final l = AppLocalizations.of(context)!;
    final sure = await ConfirmActionDialog.show(
      context: context,
      icon: Icons.cancel_outlined,
      title: l.salesCancelTitle,
      message: l.salesCancelMessage(detail.order.number),
      confirmText: l.salesCancelConfirm,
      discardText: l.salesKeepOrder,
      accentColor: AppColors.danger,
    );
    if (!(sure ?? false) || !mounted) return;
    await _after(await _cubit.cancel(), l.salesCancelled);
  }

  /// The order's printables in the common reports sheet (download on a tap, open in the phone's PDF
  /// viewer, share or print from there). Approved orders have the sales order PDF.
  void _openReports(SalesOrder order) {
    final l = AppLocalizations.of(context)!;
    DocumentReportsSheet.show(
      context: context,
      documentName: order.number,
      reports: [
        DocumentReportEntity(type: 'sale-order', name: l.salesDetailTitle, filename: '${order.number}.pdf'),
      ],
      download: (_) => _cubit.downloadPdf(),
    );
  }

  Future<void> _after(Failure? failure, String done) async {
    if (!mounted) return;
    final l = AppLocalizations.of(context)!;
    if (failure != null) {
      await AppErrorDialog.show(context: context, message: ErrorText.ofFailure(l, failure));
    } else {
      _changed = true;
      AppSnackBar.showSuccess(context: context, message: done);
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
      child: BlocBuilder<SalesOrderDetailCubit, SalesOrderDetailState>(
        bloc: _cubit,
        builder: (context, state) => switch ((state.detail, state.failure)) {
          (null, final failure?) => DetailPlainScaffold(
            title: l.salesDetailTitle,
            body: DetailErrorView(message: ErrorText.ofFailure(l, failure), onRetry: () => _cubit.load(widget.orderId)),
          ),
          (null, _) => DetailPlainScaffold.loading(title: l.salesDetailTitle),
          (final SalesOrderDetail detail, _) => _loaded(l, detail, state.busy),
        },
      ),
    );
  }

  Widget _loaded(AppLocalizations l, SalesOrderDetail detail, bool busy) {
    final order = detail.order;
    final header = detail.header;
    final customer = header.customer;
    final cancelled = order.status == SalesOrderStatus.cancelled;
    final painter = cancelled ? const DetailHeroGradientPainter.danger() : const DetailHeroGradientPainter();
    final (status, tone) = salesStatusLabel(l, order.status);
    final currency = order.currency;
    final deliveryAuth = deliveryAuthLabel(l, order.deliveryAuth);
    final discount = detail.lines.fold(0.0, (sum, line) => sum + line.discAmount + line.finalDisc);

    return DetailHeroScaffold(
      onRefresh: () => _cubit.load(widget.orderId),
      bar: (layout) => DetailHeroBar(
        title: order.number,
        subtitle: l.salesDetailTitle,
        gutter: layout.gutter,
        maxContentWidth: layout.maxContentWidth,
        onBack: _back,
        painter: painter,
        // Approved: its PDF, through the reports sheet.
        actionIcon: order.status == SalesOrderStatus.approved ? AssetIcons.download : null,
        actionLabel: order.status == SalesOrderStatus.approved ? l.salesDownloadPdf : null,
        onAction: order.status == SalesOrderStatus.approved ? () => _openReports(order) : null,
      ),
      hero: (layout) => DetailHero(
        overlap: layout.overlap,
        gutter: layout.gutter,
        maxContentWidth: layout.maxContentWidth,
        painter: painter,
        chips: [
          DetailHeroChip(label: status, icon: AssetIcons.receipt, fill: tone.soft, ink: tone.ink),
          if (order.typeName.isNotEmpty)
            DetailHeroChip(label: order.typeName, icon: AssetIcons.tag, fill: AppColors.bgMuted, ink: AppColors.fgSoft),
          // The delivery authorisation ("DA Status"), once asked for.
          if (deliveryAuth case (final label, final daTone))
            DetailHeroChip(label: label, icon: AssetIcons.truck, fill: daTone.soft, ink: daTone.ink),
          if (detail.causes.isNotEmpty && order.status != SalesOrderStatus.approved)
            DetailHeroChip(
              label: l.salesCausesChip(detail.causes.length),
              icon: AssetIcons.triangleAlert,
              fill: AppColors.danger50,
              ink: AppColors.danger700,
            ),
        ],
        amount: DetailHeroAmount(
          label: l.salesTotalDue,
          amount: detail.total,
          format: (v) => money(v, currency),
          date: order.date,
          struck: cancelled,
        ),
        breakdown: DetailHeroBreakdown(
          figures: [
            DetailHeroFigure(label: l.salesTaxableShort, value: money(detail.taxable, currency)),
            if (detail.vatAmount > 0) DetailHeroFigure(label: l.salesVat, value: money(detail.vatAmount, currency)),
          ],
        ),
        party: DetailHeroPartyCard(icon: AssetIcons.store, name: customer.name, subtitle: '${customer.code} · ${customer.customerType}'),
      ),
      cards: [
        _StatusCard(key: const ValueKey('status'), detail: detail),
        if (detail.causes.isNotEmpty) AcceptanceBanner(key: const ValueKey('causes'), causes: detail.causes, currency: currency),
        DashboardSectionCard(
          key: const ValueKey('lines'),
          title: l.salesOrderLines,
          trailingText: l.salesProductCount(detail.lines.length),
          spacing: UISpace.space2Half,
          elevated: true,
          children: [
            DetailUnitChips.totals([for (final line in detail.lines) (line.qty, line.uom)]),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, line) in detail.lines.indexed)
                  _LineTile(
                    line: line,
                    showProgress: order.status == SalesOrderStatus.approved,
                    isFirst: i == 0,
                    isLast: i == detail.lines.length - 1,
                    currency: currency,
                  ),
              ],
            ),
          ],
        ),
        DetailPaymentSummaryCard(
          key: const ValueKey('summary'),
          title: l.salesTotals,
          rows: [
            if (discount > 0)
              DetailSummaryRow(label: l.salesDiscount, value: '− ${money(discount, currency)}', valueColor: AppColors.success700),
            DetailSummaryRow(label: l.salesTaxable, value: money(detail.taxable, currency)),
            if (detail.vatAmount > 0)
              DetailSummaryRow(label: l.salesVatAmount(qtyText(SalesOrderMath.vatRate)), value: money(detail.vatAmount, currency)),
            if (detail.commission > 0)
              DetailSummaryRow(label: l.salesCommission, note: l.salesCommissionNote, value: money(detail.commission, currency)),
          ],
          totalLabel: l.salesTotalDue,
          total: money(detail.total, currency),
        ),
        if (header.note.isNotEmpty) DetailNoteCard(key: const ValueKey('note'), title: l.salesNoteTitle, note: header.note),
        DetailInfoCard(
          key: const ValueKey('info'),
          rows: [
            ...salesHeaderRows(l, header, orderDate: order.date, number: order.number),
            if (detail.piReference.isNotEmpty) (l.salesPiReference, detail.piReference),
            if (order.approvedAt case final approved?)
              (l.salesApprovalDate, DateFormat('MMM d, yyyy, h:mm a', l.localeName).format(approved)),
            (l.salesDaStatus, deliveryAuth?.$1 ?? '—'),
            (l.salesInvoiceStatus, invoiceStatusLabel(l, order.invoiceStatus).$1),
            (l.salesQuotationDate, DateFormat('MMM d, yyyy, h:mm a', l.localeName).format(detail.quotationDate)),
            (l.salesDocuments, '${detail.documentCount}'),
            (l.salesInvoices, '${detail.invoiceCount}'),
          ],
        ),
        DetailContactsCard(
          key: const ValueKey('contacts'),
          title: l.salesCustomerContacts,
          rows: [
            if (customer.contactPerson.isNotEmpty)
              DetailContactRow(
                avatar: DetailInitialsAvatar(name: customer.contactPerson),
                label: l.salesContactPerson,
                value: customer.contactPerson,
              ),
            if (customer.phone.isNotEmpty)
              DetailContactRow(
                avatar: const DetailIconAvatar(icon: AssetIcons.phone, fill: AppColors.brand50, ink: AppColors.primary),
                label: l.salesPhone,
                value: customer.phone,
              ),
            if (header.deliveryAddress case final address?)
              DetailContactRow(
                avatar: const DetailIconAvatar(icon: AssetIcons.mapPin, fill: AppColors.bgMuted, ink: AppColors.fgSoft),
                label: l.salesDeliveryAddress,
                value: address.address,
              ),
          ],
        ),
      ],
      footer: switch (order.status) {
        SalesOrderStatus.draft => DetailStickyFooter(
          child: Row(
            children: [
              Expanded(
                child: DangerButtonWidget(
                  text: l.salesCancelShort,
                  size: ButtonSize.lg,
                  isLoading: busy,
                  onPressed: () => _cancel(detail),
                ),
              ),
              const SizedBox(width: UISpace.space3),
              Expanded(
                flex: 2,
                child: PrimaryButtonWidget(
                  text: l.salesSubmit,
                  size: ButtonSize.lg,
                  isLoading: busy,
                  onPressed: () => _submit(detail),
                ),
              ),
            ],
          ),
        ),
        SalesOrderStatus.salesApproval => DetailStickyFooter(
          child: DangerButtonWidget(
            text: l.salesCancelConfirm,
            width: double.infinity,
            size: ButtonSize.lg,
            isLoading: busy,
            onPressed: () => _cancel(detail),
          ),
        ),
        _ => null,
      },
    );
  }
}

/// The status bar, and under it each step the order has been through: who, when, and why.
class _StatusCard extends StatelessWidget {
  final SalesOrderDetail detail;

  const _StatusCard({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final format = DateFormat('MMM d, h:mm a', l.localeName);

    return DashboardSectionCard(
      title: l.salesStatus,
      elevated: true,
      spacing: UISpace.space3,
      children: [
        SalesStatusStepper(status: detail.order.status),
        for (final event in detail.events.reversed)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(salesStatusIcon(event.status), size: UISpace.iconS, color: salesStatusLabel(l, event.status).$2.strong),
              const SizedBox(width: UISpace.space2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabelBold(salesStatusLabel(l, event.status).$1),
                    Caption(
                      [format.format(event.at), if (event.by.isNotEmpty) event.by].join(' · '),
                      color: AppColors.fgMuted,
                    ),
                    if (event.note.isNotEmpty) BodySmall(event.note, color: AppColors.danger700),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// A line of a saved order: product, code and packing; quantity × price and the subtotal; and, once
/// approved, how much has been delivered and invoiced as a bar.
class _LineTile extends StatelessWidget {
  final SalesOrderLine line;
  final bool showProgress;
  final bool isFirst;
  final bool isLast;

  final String currency;

  const _LineTile({
    required this.line,
    required this.showProgress,
    required this.isFirst,
    required this.isLast,
    this.currency = 'BDT',
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final discount = line.discAmount + line.finalDisc;

    return DetailLineTile(
      thumb: const DetailProductThumb(),
      name: line.productName,
      meta: DetailProductMeta(code: line.productCode),
      strip: DetailPriceStrip(
        quantity: '${qtyText(line.qty)} ${line.uom}',
        rate: '× ${money(line.unitPrice, currency)}',
        total: money(line.subtotal, currency),
        footer: discount > 0 ? Align(alignment: Alignment.centerLeft, child: DetailDiscountBadge(text: money(discount, currency))) : null,
      ),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: UISpace.space1Half,
            runSpacing: UISpace.space1Half,
            children: [
              if (line.packing.isNotEmpty) DashboardTag.tone(text: line.packing, tone: DashboardTone.brand),
              if (line.priceNeedsAcceptance)
                DashboardTag.tone(
                  text: line.listPrice == null ? l.salesNoListPrice : l.salesBelowList(money(line.listPrice!, currency)),
                  tone: DashboardTone.danger,
                ),
            ],
          ),
          if (showProgress) ...[
            const SizedBox(height: UISpace.space2),
            _Progress(label: l.salesDelivered, done: line.delivered, of: line.qty, uom: line.uom, color: AppColors.success),
            const SizedBox(height: UISpace.space1Half),
            _Progress(label: l.salesInvoiced, done: line.invoiced, of: line.qty, uom: line.uom, color: AppColors.primary),
          ],
        ],
      ),
      isFirst: isFirst,
      isLast: isLast,
    );
  }
}

class _Progress extends StatelessWidget {
  final String label;
  final double done;
  final double of;
  final String uom;
  final Color color;

  const _Progress({required this.label, required this.done, required this.of, required this.uom, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 72, child: Caption(label, color: AppColors.fgMuted)),
        Expanded(
          child: AnimatedProgressBarWidget(
            value: of <= 0 ? 0.0 : (done / of).clamp(0.0, 1.0),
            activeColor: color,
            trackColor: color.withValues(alpha: 0.15),
          ),
        ),
        const SizedBox(width: UISpace.space2),
        CaptionBold('${qtyText(done)} / ${qtyText(of)} $uom'),
      ],
    );
  }
}
