import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/routes/app_routes.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/asset_icons.dart';
import 'package:gbserp/core/utils/date_time_helper.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/domain/pricing/sales_order_math.dart';
import 'package:gbserp/features/sales_order/presentation/cubit/sales_order_form_cubit.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/sales_order_widgets.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// The last look before a sales order is saved, in the detail design: the gradient header with the
/// total amount due and the customer; then why it will need acceptance (the web's red note), the
/// order's information, its lines, the totals and a note — with "Save draft" and "Submit for
/// approval" pinned to the bottom.
///
/// Shares the form's [SalesOrderFormCubit]; "Edit" goes back to it.
class SalesOrderReviewPage extends StatefulWidget {
  const SalesOrderReviewPage({super.key});

  @override
  State<SalesOrderReviewPage> createState() => _SalesOrderReviewPageState();
}

class _SalesOrderReviewPageState extends State<SalesOrderReviewPage> {
  static const int _noteMaxLength = 300;

  Future<void> _save({required bool submit}) async {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<SalesOrderFormCubit>();
    final navigator = Navigator.of(context);
    // The Sales Process asks for a document before submitting (a draft can do without).
    if (submit && cubit.state.needsDocumentToSubmit) {
      AppSnackBar.showWarning(context: context, message: l.salesDocumentsRequired);
      return;
    }

    if (submit) {
      final causes = cubit.state.causes;
      final sure = await ConfirmActionDialog.show(
        context: context,
        icon: Icons.send_rounded,
        title: l.salesSubmitTitle,
        message: causes.isEmpty ? l.salesSubmitMessage : l.salesSubmitWithCauses(causes.length),
        confirmText: l.salesSubmit,
        discardText: l.salesBackToEdit,
      );
      if (!(sure ?? false) || !mounted) return;
    }

    final order = await cubit.save(submit: submit);
    if (!mounted) return;
    if (order == null) {
      final failure = cubit.state.saveFailure;
      await AppErrorDialog.show(context: context, message: failure == null ? null : ErrorText.ofFailure(l, failure));
      return;
    }
    navigator.pushNamedAndRemoveUntil(
      AppRoutes.salesOrderConfirm,
      (route) => route.settings.name == AppRoutes.dashboard || route.isFirst,
      arguments: order,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SalesOrderFormCubit, SalesOrderFormState>(
      // The note field keeps its own text; a keystroke need not rebuild every card.
      buildWhen: (previous, current) =>
          previous.header.copyWith(note: '') != current.header.copyWith(note: '') ||
          previous.lines != current.lines ||
          previous.saving != current.saving,
      builder: _page,
    );
  }

  Widget _page(BuildContext context, SalesOrderFormState state) {
    final l = AppLocalizations.of(context)!;
    final header = state.header;
    final currency = header.type?.currency ?? 'BDT';
    final customer = header.customer;
    final totals = state.totals;
    final causes = state.causes;
    final now = DateTime.now();
    final lines = state.lines.where((line) => line.qty > 0).toList();

    return DetailHeroScaffold(
      bar: (layout) => DetailHeroBar(
        title: l.salesReviewTitle,
        subtitle: l.salesNewTitle,
        gutter: layout.gutter,
        maxContentWidth: layout.maxContentWidth,
        onBack: () => Navigator.of(context).maybePop(),
        actionIcon: AssetIcons.pencil,
        actionLabel: l.salesEdit,
        onAction: () => Navigator.of(context).maybePop(),
      ),
      hero: (layout) => DetailHero(
        overlap: layout.overlap,
        gutter: layout.gutter,
        maxContentWidth: layout.maxContentWidth,
        chips: [
          DetailHeroChip(label: l.salesNotSaved, icon: AssetIcons.pencil, fill: AppColors.bgMuted, ink: AppColors.fgSoft),
          if (causes.isNotEmpty)
            DetailHeroChip(
              label: l.salesNeedsAcceptance,
              icon: AssetIcons.triangleAlert,
              fill: AppColors.danger50,
              ink: AppColors.danger700,
            ),
        ],
        amount: DetailHeroAmount(label: l.salesTotalDue, amount: totals.total, format: (v) => money(v, currency), date: now),
        breakdown: DetailHeroBreakdown(
          figures: [
            DetailHeroFigure(label: l.salesTaxableShort, value: money(totals.taxable, currency)),
            if (totals.vatAmount > 0) DetailHeroFigure(label: l.salesVat, value: money(totals.vatAmount, currency)),
          ],
        ),
        party: DetailHeroPartyCard(icon: AssetIcons.store, name: customer.name, subtitle: '${customer.code} · ${customer.customerType}'),
      ),
      cards: [
        if (causes.isNotEmpty) AcceptanceBanner(key: const ValueKey('causes'), causes: causes, currency: currency),
        DetailInfoCard(key: const ValueKey('info'), rows: salesHeaderRows(l, header, orderDate: now)),
        DashboardSectionCard(
          key: const ValueKey('lines'),
          title: l.salesOrderLines,
          trailingText: l.salesProductCount(lines.length),
          spacing: UISpace.space2Half,
          elevated: true,
          children: [
            DetailUnitChips.totals([for (final line in lines) (line.qty, line.product.uom)]),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, line) in lines.indexed)
                  SalesDraftLineTile(
                    line: line,
                    listPrice: state.listPriceOf(line.product),
                    isFirst: i == 0,
                    isLast: i == lines.length - 1,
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
            DetailSummaryRow(label: l.salesGross, note: l.salesProductCount(lines.length), value: money(totals.gross, currency)),
            if (totals.discount > 0)
              DetailSummaryRow(label: l.salesDiscount, value: '− ${money(totals.discount, currency)}', valueColor: AppColors.success700),
            DetailSummaryRow(label: l.salesTaxable, value: money(totals.taxable, currency)),
            if (totals.vatAmount > 0)
              DetailSummaryRow(label: l.salesVatAmount(qtyText(SalesOrderMath.vatRate)), value: money(totals.vatAmount, currency)),
            if (totals.commission > 0)
              DetailSummaryRow(label: l.salesCommission, note: l.salesCommissionNote, value: money(totals.commission, currency)),
          ],
          totalLabel: l.salesTotalDue,
          total: money(totals.total, currency),
        ),
        DetailNoteInputCard(
          key: const ValueKey('note'),
          title: l.salesNoteTitle,
          badge: l.salesOptional,
          hintText: l.salesNoteHint,
          initialValue: header.note,
          maxLength: _noteMaxLength,
          onChanged: (text) => context.read<SalesOrderFormCubit>().update((h) => h.copyWith(note: text)),
        ),
      ],
      footer: DetailStickyFooter(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (causes.isNotEmpty) ...[
              DetailFooterNote(
                icon: AssetIcons.triangleAlert,
                text: l.salesFooterCauses(causes.length),
                iconColor: AppColors.danger,
              ),
              const SizedBox(height: UISpace.space2),
            ],
            Row(
              children: [
                Expanded(
                  child: SecondaryButtonWidget(
                    text: l.salesSaveDraft,
                    size: ButtonSize.lg,
                    isLoading: state.saving,
                    onPressed: state.saving ? null : () => _save(submit: false),
                  ),
                ),
                const SizedBox(width: UISpace.space3),
                Expanded(
                  child: PrimaryButtonWidget(
                    text: l.salesSubmit,
                    size: ButtonSize.lg,
                    isLoading: state.saving,
                    onPressed: state.saving ? null : () => _save(submit: true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The order's particulars as label → value rows, the way the web lists them.
List<(String, String)> salesHeaderRows(
  AppLocalizations l,
  OrderHeader header, {
  required DateTime orderDate,
  String? number,
}) => [
  if (number != null) (l.salesOrderNumber, number),
  if (header.salesChannel case final channel?) (l.salesChannel, channel.name),
  if (header.type case final type?) (l.salesType, type.name),
  (l.salesCustomer, header.customer.display),
  if (header.invoiceAddress case final a?) (l.salesInvoiceAddress, a.address),
  if (header.deliveryAddress case final a?) (l.salesDeliveryAddress, a.address),
  if (header.deliveryMode case final mode?) (l.salesDeliveryMode, mode.name),
  (l.salesVatApplicable, vatLabel(l, header.vat)),
  (l.salesBondedApplicable, bondLabel(l, header.bond)),
  if (header.demo) (l.salesDemoSo, l.salesYes),
  if (header.operatingUnit case final unit?) (l.salesOperatingUnit, unit.name),
  (l.salesExpiration, DateTimeHelper.toDate(date: header.expiration)),
  (l.salesOrderDate, DateTimeHelper.toDate(date: orderDate, format: 'MMM d, yyyy, h:mm a')),
  if (header.pricelist case final pricelist?) (l.salesPricelist, pricelist.name),
  (l.salesRegionType, regionLabel(l, header.region)),
  if (header.poReference.isNotEmpty) (l.salesPoReference, header.poReference),
  if (header.poDate case final date?) (l.salesPoDate, DateTimeHelper.toDate(date: date)),
  (l.salesCustomerType, header.customer.customerType),
  if (header.paymentTerm case final term?) (l.salesPaymentTerms, term.name),
];

/// A line about to be saved, in the detail design: product and code, quantity × price and the
/// subtotal, with its packing, a red tag when its price needs acceptance, and its commission.
class SalesDraftLineTile extends StatelessWidget {
  final OrderLineDraft line;
  final double? listPrice;
  final bool isFirst;
  final bool isLast;

  /// The order's currency ("BDT" / "USD").
  final String currency;

  const SalesDraftLineTile({
    super.key,
    required this.line,
    required this.listPrice,
    this.isFirst = false,
    this.isLast = false,
    this.currency = 'BDT',
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final needsAcceptance = listPrice == null || line.unitPrice < listPrice!;
    final discount = line.discAmount + line.finalDisc;

    return DetailLineTile(
      thumb: const DetailProductThumb(),
      name: line.product.name,
      meta: DetailProductMeta(code: line.product.code),
      strip: DetailPriceStrip(
        quantity: '${qtyText(line.qty)} ${line.product.uom}',
        rate: '× ${money(line.unitPrice, currency)}',
        total: money(line.subtotal, currency),
        footer: discount > 0
            ? Row(
                children: [
                  Expanded(
                    child: Align(alignment: Alignment.centerLeft, child: DetailDiscountBadge(text: money(discount, currency))),
                  ),
                  const SizedBox(width: UISpace.space2),
                  Caption(
                    money(line.gross, currency),
                    color: AppColors.warning700,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: AppColors.warning700,
                  ),
                ],
              )
            : null,
      ),
      footer: Wrap(
        spacing: UISpace.space1Half,
        runSpacing: UISpace.space1Half,
        children: [
          if (line.packing case final packing?)
            DashboardTag.tone(text: packing.name, tone: DashboardTone.brand),
          if (needsAcceptance)
            DashboardTag.tone(
              text: listPrice == null ? l.salesNoListPrice : l.salesBelowList(money(listPrice!, currency)),
              tone: DashboardTone.danger,
            ),
          if (line.commission > 0)
            DashboardTag.tone(text: l.salesCommissionTag(money(line.commission, currency)), tone: DashboardTone.success),
        ],
      ),
      isFirst: isFirst,
      isLast: isLast,
    );
  }
}
