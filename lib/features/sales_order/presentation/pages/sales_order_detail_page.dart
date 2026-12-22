import 'package:flutter/material.dart';
import 'package:gbserp/core/common/auth/user_scope.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:gbserp/core/common/domain/entities/document_report.dart';
import 'package:gbserp/core/di/service_locator.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/routes/app_routes.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/asset_icons.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/domain/pricing/sales_order_math.dart';
import 'package:gbserp/features/sales_order/presentation/cubit/sales_order_detail_cubit.dart';
import 'package:gbserp/features/sales_order/presentation/pages/sales_order_review_page.dart';
import 'package:gbserp/features/sales_order/domain/repositories/sales_order_repository.dart';
import 'package:gbserp/features/sales_order/presentation/pages/sales_order_form_page.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/order_documents_card.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/order_log_sheet.dart';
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
  final SalesOrderRepository _repository = sl<SalesOrderRepository>();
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

  Future<void> _approve(SalesOrderDetail detail) async {
    final l = AppLocalizations.of(context)!;
    final sure = await ConfirmActionDialog.show(
      context: context,
      icon: Icons.verified_outlined,
      title: l.approvalApproveTitle,
      message: detail.causes.isEmpty
          ? l.approvalApproveMessage(detail.order.number)
          : l.approvalApproveWithCauses(detail.order.number, detail.causes.length),
      confirmText: l.approvalApprove,
      discardText: l.cancel,
    );
    if (!(sure ?? false) || !mounted) return;
    await _after(await _cubit.approve(), l.approvalApproved);
  }

  Future<void> _reject(SalesOrderDetail detail) async {
    final l = AppLocalizations.of(context)!;
    final reason = TextEditingController();
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l.approvalRejectTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BodySmall(l.approvalRejectMessage(detail.order.number), color: AppColors.fgMuted),
            const SizedBox(height: UISpace.space3),
            SmartTextField(controller: reason, label: l.approvalRejectReason, maxLines: 3),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialog).pop(false), child: Text(l.cancel)),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(l.approvalReject, style: const TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    final why = reason.text;
    reason.dispose();
    if (!(sure ?? false) || !mounted) return;
    await _after(await _cubit.reject(reason: why), l.approvalRejected);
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

  /// Paid in full, partly paid or not paid, over the order's invoices.
  static String _paymentLabel(AppLocalizations l, SalesOrderDetail detail) {
    final paid = detail.amountPaid ?? 0;
    final due = detail.amountDue ?? 0;
    if (due <= 0.005) return l.salesPaymentPaid;
    return paid > 0.005 ? l.salesPaymentPartial : l.salesPaymentNotPaid;
  }

  /// A new order from this one: the form opens filled in (customer, choices, products), ready to
  /// change and save — offline too.
  void _orderAgain(SalesOrderDetail detail) =>
      Navigator.of(context).pushNamed(AppRoutes.salesOrderForm, arguments: detail);

  /// The web's Discount wizard: a % on every line, a % on the whole order, or an amount.
  Future<void> _orderDiscount() async {
    final l = AppLocalizations.of(context)!;
    var kind = OrderDiscountKind.linePercent;
    final value = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (dialog, setDialog) => AlertDialog(
          title: Text(l.salesDiscountButton),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: UISpace.space2,
                runSpacing: UISpace.space2,
                children: [
                  for (final (k, label) in [
                    (OrderDiscountKind.linePercent, l.salesDiscountLines),
                    (OrderDiscountKind.orderPercent, l.salesDiscountOrder),
                    (OrderDiscountKind.amount, l.salesDiscountAmount),
                  ])
                    ChoiceChip(label: Text(label), selected: kind == k, onSelected: (_) => setDialog(() => kind = k)),
                ],
              ),
              const SizedBox(height: UISpace.space3),
              SmartTextField(
                controller: value,
                label: kind == OrderDiscountKind.amount ? l.salesDiscountAmount : '%',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialog).pop(false), child: Text(l.cancel)),
            TextButton(onPressed: () => Navigator.of(dialog).pop(true), child: Text(l.salesApply)),
          ],
        ),
      ),
    );
    final amount = double.tryParse(value.text.replaceAll(',', '').trim()) ?? 0;
    value.dispose();
    if (!(ok ?? false) || amount <= 0 || !mounted) return;
    await _after(await _cubit.discount(kind, amount), l.salesDiscountApplied);
  }

  /// The web's Final Disc. wizard on one line.
  Future<void> _finalDiscount(SalesOrderLine line) async {
    final l = AppLocalizations.of(context)!;
    final value = TextEditingController(text: line.finalDisc > 0 ? qtyText(line.finalDisc) : '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l.salesFinalDisc),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BodySmall(line.productName, color: AppColors.fgMuted),
            const SizedBox(height: UISpace.space3),
            SmartTextField(
              controller: value,
              label: l.salesFinalDisc,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialog).pop(false), child: Text(l.cancel)),
          TextButton(onPressed: () => Navigator.of(dialog).pop(true), child: Text(l.salesApply)),
        ],
      ),
    );
    final amount = double.tryParse(value.text.replaceAll(',', '').trim()) ?? 0;
    value.dispose();
    if (!(ok ?? false) || !mounted || line.id == null) return;
    await _after(await _cubit.finalDiscount(line.id!, amount), l.salesDiscountApplied);
  }

  /// A draft opened in the form, as on the web; back here it is read again.
  Future<void> _edit(SalesOrderDetail detail) async {
    await Navigator.of(context).pushNamed(AppRoutes.salesOrderForm, arguments: EditOrderArgs(detail));
    if (!mounted) return;
    _changed = true;
    await _cubit.load(widget.orderId);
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
          (final SalesOrderDetail detail, _) => _loaded(l, detail, state.busy, canApprove: state.canApprove),
        },
      ),
    );
  }

  Widget _loaded(AppLocalizations l, SalesOrderDetail detail, bool busy, {bool canApprove = false}) {
    final order = detail.order;
    final header = detail.header;
    final customer = header.customer;
    final cancelled = order.status == SalesOrderStatus.cancelled;
    final painter = cancelled ? const DetailHeroGradientPainter.danger() : const DetailHeroGradientPainter();
    final (status, tone) = salesStatusLabel(l, order.status);
    final currency = order.currency;
    final deliveryAuth = deliveryAuthLabel(l, order.deliveryAuth);
    final discount = detail.lines.fold(0.0, (sum, line) => sum + line.discAmount + line.finalDisc);

    // The figures on this page count up as it opens (see CountUpText).
    return CountUpScope(
      child: DetailHeroScaffold(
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
          countUp: true,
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
            // The web's Discount button (whole order), while the order can still change.
            if (order.status == SalesOrderStatus.draft && order.id > 0)
              Align(
                alignment: Alignment.centerLeft,
                child: SmartButton.ghost(
                  label: l.salesDiscountButton,
                  icon: Icons.percent_rounded,
                  size: SmartButtonSize.sm,
                  onPressed: busy ? null : () => _orderDiscount(),
                ),
              ),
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
                    // The web's Final Disc. wizard, on a draft's own lines.
                    onFinalDiscount: order.status == SalesOrderStatus.draft && line.id != null && !line.isFree && !busy
                        ? () => _finalDiscount(line)
                        : null,
                  ),
              ],
            ),
          ],
        ),
        // The trade offers the order got (its free lines say which product).
        if (detail.appliedPrograms.isNotEmpty)
          DashboardSectionCard(
            key: const ValueKey('programs'),
            title: l.salesProgramsApplied,
            spacing: UISpace.space2,
            children: [
              for (final p in detail.appliedPrograms)
                Row(
                  children: [
                    const Icon(Icons.local_offer_outlined, size: 18, color: AppColors.success700),
                    const SizedBox(width: UISpace.space2),
                    Expanded(child: BodySmall(p)),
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
        // The files uploaded with the order (app or web): pictures as thumbnails, others to open.
        if (order.id > 0)
          OrderDocumentsCard(
            key: ValueKey('documents-${order.id}-${detail.documentCount}'),
            load: () => _repository.orderDocuments(order.id),
            file: _repository.documentFile,
          ),
        // The web's chatter: messages, notes and tracked changes, opened on demand.
        if (order.id > 0)
          DashboardSectionCard(
            key: const ValueKey('log'),
            title: l.salesLog,
            spacing: UISpace.space2,
            children: [
              Caption(l.salesLogHint, color: AppColors.fgMuted),
              Align(
                alignment: Alignment.centerLeft,
                child: SmartButton.ghost(
                  label: l.salesLogOpen,
                  icon: Icons.forum_outlined,
                  size: SmartButtonSize.sm,
                  onPressed: () => OrderLogSheet.show(context, number: order.number, load: () => _repository.orderLog(order.id)),
                ),
              ),
            ],
          ),
        DetailInfoCard(
          key: const ValueKey('info'),
          rows: [
            ...salesHeaderRows(l, header, orderDate: order.date, number: order.number),
            if (detail.piReference.isNotEmpty) (l.salesPiReference, detail.piReference),
            if (detail.lcReference.isNotEmpty) (l.salesLcReference, detail.lcReference),
            if (detail.daStatus.isNotEmpty) (l.salesDaStatus, detail.daStatus),
            if (order.approvedAt case final approved?)
              (l.salesApprovalDate, DateFormat('MMM d, yyyy, h:mm a', l.localeName).format(approved)),
            (l.salesDaStatus, deliveryAuth?.$1 ?? '—'),
            (l.salesInvoiceStatus, invoiceStatusLabel(l, order.invoiceStatus).$1),
            // Delivery and billing, once the order is approved: where the goods are, what is billed.
            if (order.status == SalesOrderStatus.approved) ...[
              if (detail.deliveryStatus.isNotEmpty) (l.salesDeliveryStatus, detail.deliveryStatus),
              if (detail.deliveryCount > 0) (l.salesDeliveries, '${detail.deliveryCount}'),
              if (detail.amountInvoiced case final billed?) (l.salesAmountInvoiced, money(billed, currency)),
              if (detail.amountToInvoice case final left? when left > 0) (l.salesAmountToInvoice, money(left, currency)),
              // Money in: from the posted invoices.
              if (detail.amountPaid != null) (l.salesPaymentStatus, _paymentLabel(l, detail)),
              if (detail.amountPaid case final paid? when paid > 0) (l.salesAmountPaid, money(paid, currency)),
              if (detail.amountDue case final due? when due > 0) (l.salesAmountDue, money(due, currency)),
            ],
            (l.salesQuotationDate, DateFormat('MMM d, yyyy, h:mm a', l.localeName).format(detail.quotationDate)),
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
        // Waiting for this user's approval: Reject / Approve.
        _ when canApprove => DetailStickyFooter(
          child: Row(
            children: [
              Expanded(
                child: DangerButtonWidget(
                  text: l.approvalReject,
                  size: ButtonSize.lg,
                  isLoading: busy,
                  onPressed: () => _reject(detail),
                ),
              ),
              const SizedBox(width: UISpace.space3),
              Expanded(
                flex: 2,
                child: PrimaryButtonWidget(
                  text: l.approvalApprove,
                  size: ButtonSize.lg,
                  isLoading: busy,
                  onPressed: () => _approve(detail),
                ),
              ),
            ],
          ),
        ),
        // Three actions don't fit in one row on a phone: Submit full width on top, Edit and Cancel
        // side by side under it.
        SalesOrderStatus.draft => DetailStickyFooter(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PrimaryButtonWidget(
                text: l.salesSubmit,
                width: double.infinity,
                size: ButtonSize.lg,
                isLoading: busy,
                onPressed: () => _submit(detail),
              ),
              const SizedBox(height: UISpace.space2),
              Row(
                children: [
                  // Edit the draft (lines, qty, prices, choices), as on the web.
                  if (detail.order.id > 0) ...[
                    Expanded(
                      child: SecondaryButtonWidget(
                        text: l.salesEdit,
                        size: ButtonSize.md,
                        onPressed: busy ? null : () => _edit(detail),
                      ),
                    ),
                    const SizedBox(width: UISpace.space2),
                  ],
                  Expanded(
                    child: DangerButtonWidget(
                      text: l.salesCancelShort,
                      size: ButtonSize.md,
                      isLoading: busy,
                      onPressed: () => _cancel(detail),
                    ),
                  ),
                ],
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
        // Approved, with the zone, or cancelled: the same order again, in one tap.
        // (Not for a zonal / divisional manager: they don't take orders.)
        _ when !sl<UserScope>().value.isArea && detail.lines.any((line) => line.productId != null) => DetailStickyFooter(
          child: PrimaryButtonWidget(
            text: l.salesOrderAgain,
            width: double.infinity,
            size: ButtonSize.lg,
            prefixIcon: const Icon(Icons.replay_rounded, color: Colors.white, size: 20),
            onPressed: () => _orderAgain(detail),
          ),
        ),
        _ => null,
      },
      ),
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

  /// Opens the Final Disc. wizard for this line; null when it can't change.
  final VoidCallback? onFinalDiscount;

  const _LineTile({
    required this.line,
    required this.showProgress,
    required this.isFirst,
    required this.isLast,
    this.currency = 'BDT',
    this.onFinalDiscount,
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
              // A trade offer's free product / discount: marked, with what it was given for.
              if (line.isFree) DashboardTag.tone(text: l.salesFreeLine, tone: DashboardTone.success),
              if (line.isOfferDiscount) DashboardTag.tone(text: l.salesOfferDiscountLine, tone: DashboardTone.success),
              // Odoo's own checks (red on the web).
              if (line.priceNotApproved) DashboardTag.tone(text: l.salesPriceNotApprovedShort, tone: DashboardTone.danger),
              if (line.commissionOutOfRange) DashboardTag.tone(text: l.salesCommissionOutOfRangeShort, tone: DashboardTone.danger),
              // Delivery: authorised, blocked, scheduled.
              if (line.daQty > 0) DashboardTag.tone(text: l.salesDaQty(qtyText(line.daQty)), tone: DashboardTone.info),
              if (line.blockedQty > 0) DashboardTag.tone(text: l.salesBlockedQty(qtyText(line.blockedQty)), tone: DashboardTone.warning),
              if (line.pendingScheduleQty case final p? when p > 0)
                DashboardTag.tone(text: l.salesPendingSchedule(qtyText(p)), tone: DashboardTone.warning),
              if (line.packing.isNotEmpty) DashboardTag.tone(text: line.packing, tone: DashboardTone.brand),
              if (line.priceNeedsAcceptance)
                DashboardTag.tone(
                  text: line.listPrice == null ? l.salesNoListPrice : l.salesBelowList(money(line.listPrice!, currency)),
                  tone: DashboardTone.danger,
                ),
            ],
          ),
          if (onFinalDiscount != null)
            Align(
              alignment: Alignment.centerLeft,
              child: SmartButton.ghost(
                label: line.finalDisc > 0 ? '${l.salesFinalDisc}: ${money(line.finalDisc, currency)}' : l.salesFinalDisc,
                icon: Icons.edit_outlined,
                size: SmartButtonSize.sm,
                onPressed: onFinalDiscount,
              ),
            ),
          if (line.offerNote.isNotEmpty) ...[
            const SizedBox(height: UISpace.space1),
            Caption(line.offerNote, color: AppColors.success700),
          ],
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
        CountUpText('${qtyText(done)} / ${qtyText(of)} $uom', builder: (t) => CaptionBold(t)),
      ],
    );
  }
}
