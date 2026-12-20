import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/common/connectivity/connectivity_cubit.dart';
import 'package:gbserp/core/common/connectivity/connectivity_state.dart';
import 'package:gbserp/core/di/service_locator.dart';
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
import 'package:gbserp/features/sales_order/presentation/pages/sales_order_review_page.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/customer_dues_sheet.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/order_attachments_card.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/sales_line_widgets.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/sales_order_widgets.dart';
import 'package:intl/intl.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// A new sales order for one customer — the web's order form, one card at a time:
///
/// * **Customer** — name, code and type, balance against credit limit.
/// * **Order info** — sales channel, type, pricelist, payment terms, region (Local / Foreign),
///   VAT / Non VAT, Bonded / Non Bonded, demo SO.
/// * **Delivery** — invoice and delivery address, delivery mode, operating unit, expiration,
///   PO / reference and PO date.
/// * **Order lines** — each product with quantity × price and its subtotal; "Add product" opens the
///   catalogue, a tap on a line opens its fields (packing, commission, discounts).
/// * **Totals** — taxable amount (VAT excluded), VAT, total amount due; and why the order will need
///   acceptance, live, as the lines change.
///
/// "Review order" at the bottom.
class SalesOrderFormPage extends StatefulWidget {
  /// The customer to start on; null opens the form empty, the customer picked on it (as the web's
  /// "New" does).
  final Customer? customer;

  /// "Order again": the earlier order the form starts from (its customer, choices and products).
  final SalesOrderDetail? repeatOf;

  /// A draft order opened for editing: saving writes it back.
  final SalesOrderDetail? editOf;

  const SalesOrderFormPage({super.key, this.customer, this.repeatOf, this.editOf});

  @override
  State<SalesOrderFormPage> createState() => _SalesOrderFormPageState();
}

class _SalesOrderFormPageState extends State<SalesOrderFormPage> {
  late final SalesOrderFormCubit _cubit = sl<SalesOrderFormCubit>(
    param1: widget.customer ?? widget.editOf?.header.customer ?? widget.repeatOf?.header.customer,
  );

  @override
  void initState() {
    super.initState();
    _begin();
  }

  /// Loads the form, then fills it: from the earlier order ("Order again"), or — for a plain new
  /// order — from the draft kept last time, if the user wants to continue it. From then on every
  /// change is kept as the draft.
  Future<void> _begin() async {
    await _cubit.start();
    if (!mounted) return;
    if (widget.editOf case final draft?) {
      _cubit.editFrom(draft);
      // Editing a saved draft: no phone draft for it.
      return;
    } else if (widget.repeatOf case final earlier?) {
      _cubit.repeatFrom(earlier);
    } else if (widget.customer == null) {
      final draft = await _cubit.savedDraft();
      if (draft != null && mounted) {
        final l = AppLocalizations.of(context)!;
        final customer = '${(draft['customer'] as Map?)?['name'] ?? ''}';
        final count = (draft['lines'] as List?)?.length ?? 0;
        final at = DateTime.tryParse('${draft['savedAt']}');
        final again = await ConfirmActionDialog.show(
          context: context,
          icon: Icons.history_rounded,
          title: l.salesDraftResumeTitle,
          message: l.salesDraftResumeMessage(
            customer.isEmpty ? '—' : customer,
            count,
            at == null ? '' : DateFormat('MMM d, h:mm a', l.localeName).format(at),
          ),
          confirmText: l.salesDraftContinue,
          discardText: l.salesDraftDiscard,
        );
        if (!mounted) return;
        if (again ?? false) {
          _cubit.restoreDraft(draft);
        } else {
          await _cubit.discardDraft();
        }
      }
    }
    _cubit.watchDraft();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  // --- Actions ----------------------------------------------------------------------------------

  Future<bool> _confirmLeave() async {
    if (_cubit.state.lines.isEmpty) return true;
    final l = AppLocalizations.of(context)!;
    final leave = await ConfirmActionDialog.show(
      context: context,
      icon: Icons.remove_shopping_cart_outlined,
      title: l.salesLeaveTitle,
      message: l.salesLeaveMessage,
      confirmText: l.salesLeaveConfirm,
      discardText: l.cancel,
    );
    // Leaving on purpose throws the order away, its draft too.
    if (leave ?? false) await _cubit.discardDraft();
    return leave ?? false;
  }

  Future<void> _pickDate(DateTime initial, ValueChanged<DateTime> onPicked, {DateTime? first}) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first ?? today.subtract(const Duration(days: 365)),
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) onPicked(picked);
  }

  Future<void> _addProduct() async {
    // Prices come from the customer's pricelist: the customer first.
    if (_cubit.state.header.customer.isNone) {
      SmartToast.info(context, AppLocalizations.of(context)!.salesPickCustomerFirst);
      return;
    }
    final product = await ProductPickerSheet.show(context, _cubit);
    if (product == null || !mounted) return;
    await _editLine(_cubit.newLine(product), isNew: _cubit.state.lineOf(product.id) == null);
  }

  Future<void> _editLine(OrderLineDraft line, {bool isNew = false}) async {
    final result = await LineEditorSheet.show(
      context,
      line: line,
      listPrice: _cubit.state.listPriceOf(line.product),
      isNew: isNew,
      currency: _cubit.state.header.type?.currency ?? 'BDT',
      // Price, commission and discounts as Odoo's form fills them in.
      autoFill: _cubit.autoFill,
      maxDiscount: _cubit.state.approved[line.product.id]?.maxDiscount,
      lineChange: _cubit.lineChange,
      offers: offersFor(_cubit.state.programs, line.product.id),
    );
    switch (result) {
      case LineSaved(:final line):
        _cubit.putLine(line);
      case LineRemoved():
        _cubit.removeLine(line.product.id);
      case null:
        break;
    }
  }

  void _review(SalesOrderFormState state) {
    final l = AppLocalizations.of(context)!;
    final missing = state.missing;
    if (missing.isNotEmpty) {
      final message = switch (missing.first) {
        SalesOrderFormMissing.customer => l.salesPickCustomerFirst,
        SalesOrderFormMissing.lines => l.salesNeedLines,
        SalesOrderFormMissing.price => l.salesEnterPrice,
        SalesOrderFormMissing.salesChannel => l.salesFillRequired(l.salesChannel),
        SalesOrderFormMissing.type => l.salesFillRequired(l.salesType),
        SalesOrderFormMissing.pricelist => l.salesFillRequired(l.salesPricelist),
        SalesOrderFormMissing.vat => l.salesFillRequired(l.salesVatApplicable),
        SalesOrderFormMissing.bond => l.salesFillRequired(l.salesBondedApplicable),
        SalesOrderFormMissing.documents => l.salesDocumentsRequired,
        SalesOrderFormMissing.pi => l.salesFillRequired(l.salesPiReference),
      };
      AppSnackBar.showWarning(context: context, message: message);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: AppRoutes.salesOrderReview),
        builder: (_) => BlocProvider.value(value: _cubit, child: const SalesOrderReviewPage()),
      ),
    );
  }

  // --- Build ------------------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return BlocBuilder<SalesOrderFormCubit, SalesOrderFormState>(
      bloc: _cubit,
      builder: (context, state) => PopScope(
        canPop: state.lines.isEmpty,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          final navigator = Navigator.of(context);
          if (await _confirmLeave()) navigator.pop();
        },
        child: Scaffold(
          backgroundColor: AppColors.bg,
          appBar: PrimaryAppBarWidget(
            title: l.salesNewTitle,
            subtitle: state.header.customer.isNone ? null : state.header.customer.display,
          ),
          body: switch (state) {
            _ when state.loading => const SkeletonList(),
            _ when state.failure != null => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BodySmall(ErrorText.ofFailure(l, state.failure!), color: AppColors.fgMuted, align: TextAlign.center),
                  const SizedBox(height: UISpace.space2),
                  GhostButtonWidget(text: l.retry, size: ButtonSize.sm, onPressed: _cubit.start),
                ],
              ),
            ),
            _ => _form(l, state),
          },
          bottomNavigationBar: state.loading || state.failure != null
              ? null
              : SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space2, UISpace.paddingM, UISpace.paddingM),
                    child: PrimaryButtonWidget(
                      width: double.infinity,
                      text: l.salesReviewButton(money(state.totals.total, state.header.type?.currency ?? 'BDT')),
                      onPressed: () => _review(state),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _form(AppLocalizations l, SalesOrderFormState state) {
    final header = state.header;
    // The order type sets the currency: an L/C(USD-…) order is in dollars.
    final currency = header.type?.currency ?? 'BDT';
    final options = state.options;
    final customer = header.customer;
    final totals = state.totals;
    final causes = state.causes;

    List<DropdownMenuItem<T>> items<T>(List<T> list, String Function(T) name) => [
      for (final item in list)
        DropdownMenuItem(
          value: item,
          child: BodySmall(name(item), maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
    ];

    Widget choice(String label, Widget control) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Eyebrow(label, color: AppColors.fgMuted),
        const SizedBox(height: UISpace.space1Half),
        control,
      ],
    );

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space3, UISpace.paddingM, UISpace.space8),
      children: [
        const _OfflineOrderNote(),
        // --- Customer
        DashboardSectionCard(
          title: l.salesCustomer,
          spacing: UISpace.space3,
          children: [
            // A dropdown with search, as the web's Customer field: picking one fills in their
            // region, addresses, sales channel, pricelist and payment terms.
            SearchableDropdownWidget<Customer>(
              labelText: l.salesCustomer,
              hintText: l.salesPickCustomer,
              isRequired: true,
              value: customer.isNone ? null : customer,
              search: _cubit.searchCustomers,
              // All customers, 20 at a time: the next ones load as the list is scrolled.
              searchPage: _cubit.searchCustomers,
              pageSize: SalesOrderFormCubit.customerPage,
              itemLabel: (c) => c.display,
              itemSubtitle: (c) => '${c.customerType} · ${l.salesLimitMeta(money(c.creditLimit))}',
              same: (a, b) => a.id == b.id,
              onChanged: _cubit.setCustomer,
              searchHint: l.salesCustomerSearchHint,
              emptyText: l.salesNoCustomers,
            ),
            // Not in Odoo yet: ask for them (an admin approves), then order.
            if (customer.isNone)
              Align(
                alignment: Alignment.centerLeft,
                child: SmartButton.ghost(
                  label: l.customerRequestFromOrder,
                  icon: Icons.add_business_outlined,
                  size: SmartButtonSize.sm,
                  expand: false,
                  onPressed: () => Navigator.of(context).pushNamed(AppRoutes.customerRequestForm),
                ),
              ),
            if (!customer.isNone) ...[
              if (customer.phone.isNotEmpty || customer.contactPerson.isNotEmpty)
                Caption(
                  [customer.customerType, customer.contactPerson, customer.phone].where((s) => s.isNotEmpty).join(' · '),
                  color: AppColors.fgMuted,
                ),
              CustomerCreditFigures(customer: customer, orderTotal: totals.total, loading: state.loadingCredit),
              // Their unpaid invoices: how much is late, since when, last payment.
              Align(
                alignment: Alignment.centerLeft,
                child: SmartButton.ghost(
                  label: l.duesSee,
                  icon: Icons.receipt_long_outlined,
                  size: SmartButtonSize.sm,
                  onPressed: () => CustomerDuesSheet.show(context, customer: customer, load: _cubit.dues),
                ),
              ),
              // Trade offers (Odoo sales programs) running for this customer; those Odoo applies
              // to this order are marked.
              if (state.programs.isNotEmpty) _ProgramsBox(programs: state.programs, applied: state.appliedPrograms),
            ],
          ],
        ),
        const SizedBox(height: UISpace.space4),

        // --- Order info
        DashboardSectionCard(
          title: l.salesOrderInfo,
          spacing: UISpace.space3,
          children: [
            PrimaryDropdownWidget<OrderOption>(
              labelText: l.salesChannel,
              isRequired: true,
              // Only the customer's functional units: another unit's channel makes Odoo refuse it.
              value: state.channels.contains(header.salesChannel) ? header.salesChannel : null,
              items: items(state.channels, (o) => o.name),
              onChanged: (v) => _cubit.update((h) => h.copyWith(salesChannel: v)),
            ),
            if (!customer.isNone && state.channels.length < options.salesChannels.length)
              Caption(l.salesChannelsForCustomer, color: AppColors.fgMuted),
            PrimaryDropdownWidget<OrderType>(
              labelText: l.salesType,
              isRequired: true,
              value: header.type,
              items: items(options.types, (t) => t.name),
              onChanged: (v) => _cubit.update((h) => h.copyWith(type: v)),
            ),
            // L/C, TT or contract sales: the proforma invoice (PI), required as on the web.
            if (header.needsPi)
              PrimaryDropdownWidget<OrderOption>(
                labelText: l.salesPiReference,
                isRequired: true,
                value: state.pis.contains(header.pi) ? header.pi : null,
                items: items(state.pis, (o) => o.name),
                onChanged: (v) => _cubit.update((h) => h.copyWith(pi: () => v)),
              ),
            if (header.needsPi && state.pis.isEmpty && !customer.isNone)
              Caption(l.salesNoPi, color: AppColors.warning700),
            PrimaryDropdownWidget<Pricelist>(
              labelText: l.salesPricelist,
              isRequired: true,
              value: header.pricelist,
              items: items(options.pricelists, (p) => p.name),
              onChanged: (v) {
                if (v != null) _cubit.setPricelist(v);
              },
            ),
            PrimaryDropdownWidget<OrderOption>(
              labelText: l.salesPaymentTerms,
              value: header.paymentTerm,
              items: items(options.paymentTerms, (o) => o.name),
              onChanged: (v) => _cubit.update((h) => h.copyWith(paymentTerm: v)),
            ),
            choice(
              l.salesRegionType,
              DashboardSegmentedControl(
                labels: [l.salesRegionLocal, l.salesRegionForeign],
                selected: header.region.index,
                onSelected: (i) => _cubit.update((h) => h.copyWith(region: RegionType.values[i])),
              ),
            ),
            choice(
              l.salesVatApplicable,
              DashboardSegmentedControl(
                labels: [l.salesVat, l.salesNonVat],
                selected: (header.vat ?? VatType.nonVat).index,
                onSelected: (i) => _cubit.update((h) => h.copyWith(vat: VatType.values[i])),
              ),
            ),
            choice(
              l.salesBondedApplicable,
              DashboardSegmentedControl(
                labels: [l.salesBonded, l.salesNonBonded],
                selected: (header.bond ?? BondType.nonBonded).index,
                onSelected: (i) => _cubit.update((h) => h.copyWith(bond: BondType.values[i])),
              ),
            ),
            SmartSwitchTile(
              title: l.salesDemoSo,
              subtitle: l.salesDemoSoHint,
              value: header.demo,
              onChanged: (v) => _cubit.update((h) => h.copyWith(demo: v)),
            ),
          ],
        ),
        const SizedBox(height: UISpace.space4),

        // --- Delivery
        DashboardSectionCard(
          title: l.salesDeliveryInfo,
          spacing: UISpace.space3,
          children: [
            PrimaryDropdownWidget<CustomerAddress>(
              labelText: l.salesInvoiceAddress,
              value: header.invoiceAddress,
              items: items(customer.addresses, (a) => '${a.label} — ${a.address}'),
              onChanged: (v) => _cubit.update((h) => h.copyWith(invoiceAddress: v)),
            ),
            PrimaryDropdownWidget<CustomerAddress>(
              labelText: l.salesDeliveryAddress,
              value: header.deliveryAddress,
              items: items(customer.addresses, (a) => '${a.label} — ${a.address}'),
              onChanged: (v) => _cubit.update((h) => h.copyWith(deliveryAddress: v)),
            ),
            PrimaryDropdownWidget<OrderOption>(
              labelText: l.salesDeliveryMode,
              value: header.deliveryMode,
              items: items(options.deliveryModes, (o) => o.name),
              onChanged: (v) => _cubit.update((h) => h.copyWith(deliveryMode: v)),
            ),
            PrimaryDropdownWidget<OrderOption>(
              labelText: l.salesOperatingUnit,
              value: header.operatingUnit,
              items: items(options.operatingUnits, (o) => o.name),
              onChanged: (v) => _cubit.update((h) => h.copyWith(operatingUnit: v)),
            ),
            choice(
              l.salesExpiration,
              FilterDropdownBox(
                icon: Icons.event_busy_outlined,
                label: DateTimeHelper.toDate(date: header.expiration),
                isActive: true,
                onTap: () => _pickDate(
                  header.expiration,
                  (d) => _cubit.update((h) => h.copyWith(expiration: d)),
                  first: DateUtils.dateOnly(DateTime.now()),
                ),
              ),
            ),
            PrimaryTextFieldWidget(
              labelText: l.salesPoReference,
              optionalText: l.salesOptional,
              initialValue: header.poReference,
              textInputAction: TextInputAction.done,
              onChanged: (v) => _cubit.update((h) => h.copyWith(poReference: v)),
            ),
            choice(
              l.salesPoDate,
              FilterDropdownBox(
                icon: Icons.event_outlined,
                label: header.poDate == null ? l.salesPickDate : DateTimeHelper.toDate(date: header.poDate!),
                isActive: header.poDate != null,
                onTap: () => _pickDate(header.poDate ?? DateTime.now(), (d) => _cubit.update((h) => h.copyWith(poDate: () => d))),
                onClear: header.poDate == null ? null : () => _cubit.update((h) => h.copyWith(poDate: () => null)),
              ),
            ),
          ],
        ),
        const SizedBox(height: UISpace.space4),

        // --- Lines
        DashboardSectionCard(
          title: l.salesOrderLines,
          trailingText: state.lines.isEmpty ? null : l.salesProductCount(state.lines.length),
          spacing: UISpace.space2,
          children: [
            if (state.lines.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: UISpace.space3),
                child: Center(child: BodySmall(l.salesNoLines, color: AppColors.fgMuted, align: TextAlign.center)),
              ),
            for (final line in state.lines)
              SalesLineTile(
                line: line,
                listPrice: state.listPriceOf(line.product),
                onTap: () => _editLine(line),
                onRemove: () => _cubit.removeLine(line.product.id),
                currency: currency,
                offers: offersFor(state.programs, line.product.id),
              ),
            SecondaryButtonWidget(
              text: l.salesAddProduct,
              width: double.infinity,
              size: ButtonSize.lg,
              prefixIcon: const Icon(Icons.add_rounded, color: AppColors.primary, size: UISpace.iconS),
              onPressed: _addProduct,
            ),
          ],
        ),
        const SizedBox(height: UISpace.space4),

        // --- Documents
        OrderAttachmentsCard(
          files: state.attachments,
          onAdd: _cubit.addAttachment,
          onRemove: _cubit.removeAttachment,
        ),
        const SizedBox(height: UISpace.space4),

        // --- Totals
        DetailPaymentSummaryCard(
          title: l.salesTotals,
          rows: [
            DetailSummaryRow(label: l.salesTaxable, value: money(totals.taxable, currency)),
            if (header.vat == VatType.vat)
              DetailSummaryRow(label: l.salesVatAmount(qtyText(SalesOrderMath.vatRate)), value: money(totals.vatAmount, currency)),
            if (totals.commission > 0)
              DetailSummaryRow(label: l.salesCommission, note: l.salesCommissionNote, value: money(totals.commission, currency)),
          ],
          totalLabel: l.salesTotalDue,
          total: money(totals.total, currency),
        ),
        if (causes.isNotEmpty) ...[
          const SizedBox(height: UISpace.space4),
          AcceptanceBanner(causes: causes, currency: currency),
        ],
        if (header.demo) ...[
          const SizedBox(height: UISpace.space3),
          DetailFooterNote(icon: AssetIcons.info, text: l.salesDemoNote, iconColor: AppColors.warning700),
        ],
      ],
    );
  }
}

/// Offline only: says up front that this order will be kept on the phone and sent by itself, and
/// where to find it meanwhile.
class _OfflineOrderNote extends StatelessWidget {
  const _OfflineOrderNote();

  @override
  Widget build(BuildContext context) {
    final offline = context.select<ConnectivityCubit, bool>((c) => c.state is ConnectivityOffline);
    if (!offline) return const SizedBox.shrink();
    final l = AppLocalizations.of(context)!;
    const tone = SmartTone.warning;

    return Padding(
      padding: const EdgeInsets.only(bottom: UISpace.space3),
      child: Container(
        padding: const EdgeInsets.all(UISpace.space3),
        decoration: BoxDecoration(
          color: tone.soft,
          borderRadius: UIRadius.lg,
          border: Border.all(color: tone.strong.withValues(alpha: 0.25)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.cloud_off_rounded, color: tone.ink),
            const SizedBox(width: UISpace.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleSmall(l.salesOfflineFormTitle, color: tone.ink),
                  const SizedBox(height: UISpace.space1),
                  BodySmall(l.salesOfflineFormBody, color: AppColors.fgMuted),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The customer's trade offers (Odoo sales programs): name, until when, whether made for them by
/// name, and "Applied" on those Odoo applies to this order (its free products are added by Odoo).
class _ProgramsBox extends StatelessWidget {
  final List<SalesProgram> programs;
  final List<int> applied;

  const _ProgramsBox({required this.programs, required this.applied});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(UISpace.space3),
      decoration: BoxDecoration(color: AppColors.tradeOfferBg, borderRadius: UIRadius.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_offer_outlined, size: 18, color: AppColors.tradeOfferFg),
              const SizedBox(width: UISpace.space2),
              Expanded(child: LabelBold(l.salesOffersTitle(programs.length), color: AppColors.tradeOfferFg)),
            ],
          ),
          const SizedBox(height: UISpace.space2),
          for (final p in programs.take(6))
            Padding(
              padding: const EdgeInsets.only(top: UISpace.space1),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BodySmall(p.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                        Caption(
                          [
                            if (p.freeProduct) l.salesOfferFree else l.salesOfferDiscount,
                            if (p.forThisCustomer) l.salesOfferForCustomer,
                            if (p.until case final d?) l.salesOfferUntil(DateTimeHelper.toDate(date: d)),
                          ].join(' · '),
                          color: AppColors.fgMuted,
                        ),
                        for (final r in p.rewards.take(3)) Caption(offerRule(l, r), color: AppColors.tradeOfferFg),
                      ],
                    ),
                  ),
                  if (applied.contains(p.id))
                    DashboardTag.tone(text: l.salesOfferApplied, tone: DashboardTone.success, size: DashboardTagSize.small),
                ],
              ),
            ),
          if (applied.isEmpty) ...[
            const SizedBox(height: UISpace.space2),
            Caption(l.salesOffersHint, color: AppColors.tradeOfferFg),
          ],
        ],
      ),
    );
  }
}

/// The route argument that opens a draft order for editing.
class EditOrderArgs {
  final SalesOrderDetail detail;

  const EditOrderArgs(this.detail);
}
