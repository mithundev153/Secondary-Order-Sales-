import 'package:file_picker/file_picker.dart';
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
import 'package:gbserp/features/sales_order/presentation/widgets/sales_line_widgets.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/sales_order_widgets.dart';
import 'package:gbserp/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';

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

  const SalesOrderFormPage({super.key, this.customer});

  @override
  State<SalesOrderFormPage> createState() => _SalesOrderFormPageState();
}

class _SalesOrderFormPageState extends State<SalesOrderFormPage> {
  late final SalesOrderFormCubit _cubit = sl<SalesOrderFormCubit>(param1: widget.customer)..start();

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
                    padding: const EdgeInsets.fromLTRB(
                      UISpace.paddingM,
                      UISpace.space2,
                      UISpace.paddingM,
                      UISpace.paddingM,
                    ),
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
              itemLabel: (c) => c.display,
              itemSubtitle: (c) => '${c.customerType} · ${l.salesLimitMeta(money(c.creditLimit))}',
              same: (a, b) => a.id == b.id,
              onChanged: _cubit.setCustomer,
              searchHint: l.salesCustomerSearchHint,
              emptyText: l.salesNoCustomers,
            ),
            if (!customer.isNone) ...[
              if (customer.phone.isNotEmpty || customer.contactPerson.isNotEmpty)
                Caption(
                  [
                    customer.customerType,
                    customer.contactPerson,
                    customer.phone,
                  ].where((s) => s.isNotEmpty).join(' · '),
                  color: AppColors.fgMuted,
                ),
              CustomerCreditFigures(customer: customer, orderTotal: totals.total, loading: state.loadingCredit),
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
                onTap: () => _pickDate(
                  header.poDate ?? DateTime.now(),
                  (d) => _cubit.update((h) => h.copyWith(poDate: () => d)),
                ),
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
                child: Center(
                  child: BodySmall(l.salesNoLines, color: AppColors.fgMuted, align: TextAlign.center),
                ),
              ),
            for (final line in state.lines)
              SalesLineTile(
                line: line,
                listPrice: state.listPriceOf(line.product),
                onTap: () => _editLine(line),
                onRemove: () => _cubit.removeLine(line.product.id),
                currency: currency,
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
        _AttachmentsCard(files: state.attachments, onAdd: _cubit.addAttachment, onRemove: _cubit.removeAttachment),
        const SizedBox(height: UISpace.space4),

        // --- Totals
        DetailPaymentSummaryCard(
          title: l.salesTotals,
          rows: [
            DetailSummaryRow(label: l.salesTaxable, value: money(totals.taxable, currency)),
            if (header.vat == VatType.vat)
              DetailSummaryRow(
                label: l.salesVatAmount(qtyText(SalesOrderMath.vatRate)),
                value: money(totals.vatAmount, currency),
              ),
            if (totals.commission > 0)
              DetailSummaryRow(
                label: l.salesCommission,
                note: l.salesCommissionNote,
                value: money(totals.commission, currency),
              ),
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

/// The order's documents: a photo of the PO taken now, or files picked (PDF, images); each removable
/// before saving. They go to Odoo with the order (offline, when it is sent).
class _AttachmentsCard extends StatelessWidget {
  final List<OrderAttachment> files;
  final ValueChanged<OrderAttachment> onAdd;
  final ValueChanged<OrderAttachment> onRemove;

  const _AttachmentsCard({required this.files, required this.onAdd, required this.onRemove});

  Future<void> _takePhoto() async {
    final photo = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 70, maxWidth: 1800);
    if (photo == null) return;
    onAdd(OrderAttachment(path: photo.path, name: photo.name, size: await photo.length()));
  }

  Future<void> _chooseFiles() async {
    // file_picker 10.3.10 (pinned in pubspec.yaml): FilePicker.platform, a nullable result.
    final picked = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
    );
    for (final f in picked?.files ?? const <PlatformFile>[]) {
      if (f.path case final path?) onAdd(OrderAttachment(path: path, name: f.name, size: f.size));
    }
  }

  static String _size(int bytes) =>
      bytes >= 1024 * 1024 ? '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB' : '${(bytes / 1024).ceil()} KB';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return DashboardSectionCard(
      title: l.salesAttachments,
      spacing: UISpace.space3,
      children: [
        Caption(l.salesAttachmentsHint, color: AppColors.fgMuted),
        for (final f in files)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space2),
            decoration: const BoxDecoration(color: AppColors.bgMuted, borderRadius: UIRadius.lg),
            child: Row(
              children: [
                Icon(
                  f.isImage ? Icons.image_outlined : Icons.picture_as_pdf_outlined,
                  color: f.isImage ? SmartTone.info.ink : SmartTone.danger.ink,
                ),
                const SizedBox(width: UISpace.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BodySmall(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Caption(_size(f.size), color: AppColors.fgMuted),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l.salesRemove,
                  icon: const Icon(Icons.close_rounded, size: 20),
                  onPressed: () => onRemove(f),
                ),
              ],
            ),
          ),
        Row(
          children: [
            Expanded(
              child: SmartButton.outline(
                label: l.salesTakePhoto,
                icon: Icons.photo_camera_outlined,
                onPressed: _takePhoto,
              ),
            ),
            const SizedBox(width: UISpace.space2),
            Expanded(
              child: SmartButton.outline(
                label: l.salesChooseFile,
                icon: Icons.attach_file_rounded,
                onPressed: _chooseFiles,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
