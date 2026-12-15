import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/asset_icons.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/presentation/cubit/sales_order_form_cubit.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/sales_order_widgets.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// The common sheet frame: rounded top, a handle, a title row with a close button, then [child].
Future<T?> showSalesSheet<T>(BuildContext context, {required Widget Function(BuildContext) builder}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.bgDefault,
    shape: const RoundedRectangleBorder(borderRadius: UIRadius.sheetTop),
    builder: builder,
  );
}

/// The product's stock as a tag: "In stock: 120 kg", "Only 20 kg in stock" (when [qty] is more),
/// "Out of stock". Null for a product that isn't stocked (or whose stock Odoo didn't give).
DashboardTag? stockTag(AppLocalizations l, Product product, {double qty = 0, DashboardTagSize size = DashboardTagSize.medium}) {
  final free = product.freeQty;
  if (free == null) return null;
  final amount = '${qtyText(free)} ${product.uom}';
  if (free <= 0) return DashboardTag.tone(text: l.salesOutOfStock, tone: DashboardTone.danger, size: size);
  if (qty > free) return DashboardTag.tone(text: l.salesOnlyInStock(amount), tone: DashboardTone.warning, size: size);
  return DashboardTag.tone(text: l.salesInStock(amount), tone: DashboardTone.success, size: size);
}

/// Whether [line] asks for more than is in stock (or the product is out of stock).
bool shortOfStock(OrderLineDraft line) {
  final free = line.product.freeQty;
  return free != null && (free <= 0 || line.qty > free);
}

class SalesSheetHeader extends StatelessWidget {
  final String title;
  final String? subtitle;

  const SalesSheetHeader({required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      children: [
        Center(
          child: Container(
            margin: const EdgeInsets.only(top: UISpace.space2),
            width: UISpace.space10,
            height: UISpace.space1,
            decoration: const BoxDecoration(color: AppColors.borderDefault, borderRadius: UIRadius.pill),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space3, UISpace.space2, UISpace.space2),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TitleSmall(title, maxLines: 2, overflow: TextOverflow.ellipsis),
                    if (subtitle case final text?) Caption(text, color: AppColors.fgMuted, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              IconButton(
                tooltip: l.salesClose,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, color: AppColors.fgMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A line on the order form: product, code and packing, quantity × price, the subtotal, and the
/// commission and discount when there are any. A price that needs acceptance is red, as on the web.
class SalesLineTile extends StatelessWidget {
  final OrderLineDraft line;
  final double? listPrice;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  /// The order's currency ("BDT" / "USD").
  final String currency;

  const SalesLineTile({
    super.key,
    required this.line,
    required this.listPrice,
    required this.onTap,
    required this.onRemove,
    this.currency = 'BDT',
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final product = line.product;
    final needsAcceptance = listPrice == null || line.unitPrice < listPrice!;
    final packs = line.packs;

    return DashboardPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(UISpace.space3),
        decoration: BoxDecoration(
          color: AppColors.bgDefault,
          borderRadius: UIRadius.lg,
          border: Border.all(color: AppColors.borderDefault),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DetailProductThumb(),
                const SizedBox(width: UISpace.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Label(product.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                      Caption(
                        [
                          product.code,
                          if (line.packing case final p?) p.name,
                        ].join(' · '),
                        color: AppColors.fgMuted,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l.salesRemove,
                  visualDensity: VisualDensity.compact,
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: UISpace.iconS),
                ),
              ],
            ),
            const SizedBox(height: UISpace.space2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space2),
              decoration: const BoxDecoration(color: AppColors.bgMuted, borderRadius: UIRadius.md),
              child: Row(
                children: [
                  Expanded(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: UISpace.space1,
                      children: [
                        LabelBold('${qtyText(line.qty)} ${product.uom}'),
                        Caption('×', color: AppColors.fgMuted),
                        LabelBold(money(line.unitPrice, currency), color: needsAcceptance ? AppColors.danger : null),
                        if (packs != null && line.packing != null)
                          Caption('(${qtyText(packs)} ${l.salesPacks})', color: AppColors.fgMuted),
                      ],
                    ),
                  ),
                  const SizedBox(width: UISpace.space2),
                  LabelBold(money(line.subtotal, currency), color: AppColors.primary),
                ],
              ),
            ),
            if (line.commission > 0 || line.discAmount > 0 || line.finalDisc > 0 || needsAcceptance || shortOfStock(line)) ...[
              const SizedBox(height: UISpace.space2),
              Wrap(
                spacing: UISpace.space1Half,
                runSpacing: UISpace.space1Half,
                children: [
                  if (shortOfStock(line)) ?stockTag(l, product, qty: line.qty),
                  if (needsAcceptance)
                    DashboardTag.tone(
                      text: listPrice == null ? l.salesNoListPrice : l.salesBelowList(money(listPrice!, currency)),
                      tone: DashboardTone.danger,
                    ),
                  if (line.commission > 0)
                    DashboardTag.tone(text: l.salesCommissionTag(money(line.commission, currency)), tone: DashboardTone.brand),
                  if (line.discAmount + line.finalDisc > 0)
                    DashboardTag.tone(
                      text: l.salesDiscountTag(money(line.discAmount + line.finalDisc, currency)),
                      tone: DashboardTone.success,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The catalogue, searchable, as a sheet: each product with its unit, packings and pricelist price
/// ("No price" when the pricelist has none). Returns the product tapped.
class ProductPickerSheet extends StatefulWidget {
  final SalesOrderFormCubit cubit;

  const ProductPickerSheet({super.key, required this.cubit});

  static Future<Product?> show(BuildContext context, SalesOrderFormCubit cubit) =>
      showSalesSheet<Product>(context, builder: (_) => ProductPickerSheet(cubit: cubit));

  @override
  State<ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<ProductPickerSheet> {
  late final _search = TextEditingController(text: widget.cubit.state.productSearch);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.85,
      child: Column(
        children: [
          SalesSheetHeader(title: l.salesAddProduct, subtitle: widget.cubit.state.header.pricelist?.name),
          SearchFieldWidget<void>(
            controller: _search,
            hintText: l.salesProductSearchHint,
            onChanged: widget.cubit.searchProducts,
            onSubmitted: widget.cubit.searchProducts,
            onClear: () {
              _search.clear();
              widget.cubit.searchProducts('');
            },
          ),
          Expanded(
            child: BlocBuilder<SalesOrderFormCubit, SalesOrderFormState>(
              bloc: widget.cubit,
              builder: (context, state) {
                if (state.loadingProducts && state.products.isEmpty) return const SkeletonList();
                if (state.products.isEmpty) {
                  return Center(child: BodySmall(l.salesNoProducts, color: AppColors.fgMuted));
                }
                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    UISpace.paddingM,
                    UISpace.space2,
                    UISpace.paddingM,
                    MediaQuery.paddingOf(context).bottom + UISpace.space4,
                  ),
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  itemCount: state.products.length,
                  separatorBuilder: (_, _) => const SizedBox(height: UISpace.space2),
                  itemBuilder: (context, i) {
                    final product = state.products[i];
                    final price = state.listPriceOf(product);
                    final added = state.lineOf(product.id) != null;
                    return DashboardPressable(
                      onTap: () => Navigator.of(context).pop(product),
                      child: Container(
                        padding: const EdgeInsets.all(UISpace.space3),
                        decoration: BoxDecoration(
                          color: added ? AppColors.brand50 : AppColors.bgDefault,
                          borderRadius: UIRadius.lg,
                          border: Border.all(color: added ? AppColors.brand100 : AppColors.borderDefault),
                        ),
                        child: Row(
                          children: [
                            const DetailProductThumb(),
                            const SizedBox(width: UISpace.space3),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Label(product.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                                  Caption(
                                    [product.code, product.uom, ...product.packings.map((p) => p.name)].join(' · '),
                                    color: AppColors.fgMuted,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (stockTag(l, product, size: DashboardTagSize.small) case final tag?) ...[
                                    const SizedBox(height: UISpace.space1),
                                    tag,
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: UISpace.space2),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (price != null)
                                  LabelBold(money(price, widget.cubit.state.header.type?.currency ?? 'BDT'), color: AppColors.primary)
                                else
                                  DashboardTag.tone(text: l.salesNoListPrice, tone: DashboardTone.danger),
                                if (added) ...[
                                  const SizedBox(height: UISpace.space1),
                                  CaptionBold(l.salesAdded, color: AppColors.primary),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// What the line editor returns: the line to keep, or that it was removed.
sealed class LineEditResult {
  const LineEditResult();
}

class LineSaved extends LineEditResult {
  final OrderLineDraft line;

  const LineSaved(this.line);
}

class LineRemoved extends LineEditResult {
  const LineRemoved();
}

/// One line's fields, as a sheet: quantity and packing, unit price (with the pricelist's beside
/// it), commission % and per unit, discount amount and final discount — and the subtotal, live.
class LineEditorSheet extends StatefulWidget {
  final OrderLineDraft line;
  final double? listPrice;
  final bool isNew;

  /// The order's currency ("BDT" / "USD").
  final String currency;

  const LineEditorSheet({
    super.key,
    required this.line,
    required this.listPrice,
    required this.isNew,
    this.currency = 'BDT',
  });

  static Future<LineEditResult?> show(
    BuildContext context, {
    required OrderLineDraft line,
    required double? listPrice,
    required bool isNew,
    String currency = 'BDT',
  }) => showSalesSheet<LineEditResult>(
    context,
    builder: (_) => LineEditorSheet(line: line, listPrice: listPrice, isNew: isNew, currency: currency),
  );

  @override
  State<LineEditorSheet> createState() => _LineEditorSheetState();
}

class _LineEditorSheetState extends State<LineEditorSheet> {
  static final _number = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))];

  late OrderLineDraft _line = widget.line;
  late final _qty = TextEditingController(text: _text(widget.line.qty));
  late final _price = TextEditingController(text: _text(widget.line.unitPrice));
  late final _commissionPercent = TextEditingController(text: _text(widget.line.commissionPercent));
  late final _commissionUnit = TextEditingController(text: _text(widget.line.commissionUnit));
  late final _disc = TextEditingController(text: _text(widget.line.discAmount));
  late final _finalDisc = TextEditingController(text: _text(widget.line.finalDisc));

  static String _text(double v) => v == 0 ? '' : qtyText(v).replaceAll(',', '');

  static double _value(String text) => double.tryParse(text.replaceAll(',', '').trim()) ?? 0;

  @override
  void dispose() {
    for (final c in [_qty, _price, _commissionPercent, _commissionUnit, _disc, _finalDisc]) {
      c.dispose();
    }
    super.dispose();
  }

  void _changed() => setState(
    () => _line = _line.copyWith(
      qty: _value(_qty.text),
      unitPrice: _value(_price.text),
      commissionPercent: _value(_commissionPercent.text),
      commissionUnit: _value(_commissionUnit.text),
      discAmount: _value(_disc.text),
      finalDisc: _value(_finalDisc.text),
    ),
  );

  void _save() {
    final l = AppLocalizations.of(context)!;
    if (_line.qty <= 0) {
      AppSnackBar.showWarning(context: context, message: l.salesEnterQty);
      return;
    }
    if (_line.unitPrice <= 0) {
      AppSnackBar.showWarning(context: context, message: l.salesEnterPrice);
      return;
    }
    if (_line.subtotal < 0) {
      AppSnackBar.showWarning(context: context, message: l.salesDiscountTooHigh);
      return;
    }
    Navigator.of(context).pop(LineSaved(_line));
  }

  Widget _field(String label, TextEditingController controller, {String? prefix, String? suffix, bool mandatory = false}) {
    return CompactTextFieldWidget(
      controller: controller,
      labelText: label,
      prefixText: prefix,
      isRequired: mandatory,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: _number,
      textInputAction: TextInputAction.next,
      onChanged: (_) => _changed(),
      suffixIcon: suffix == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(right: UISpace.space3),
              child: Center(widthFactor: 1, child: Caption(suffix, color: AppColors.fgMuted)),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final product = _line.product;
    final listPrice = widget.listPrice;
    final needsAcceptance = _line.unitPrice > 0 && (listPrice == null || _line.unitPrice < listPrice);
    final packs = _line.packs;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SalesSheetHeader(title: product.name, subtitle: '${product.code} · ${product.uom}'),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(UISpace.paddingM, 0, UISpace.paddingM, UISpace.space3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _field(l.salesQty, _qty, suffix: product.uom, mandatory: true)),
                      const SizedBox(width: UISpace.space3),
                      Expanded(child: _field(l.salesUnitPrice, _price, prefix: '৳ ', mandatory: true)),
                    ],
                  ),
                  const SizedBox(height: UISpace.space2),
                  DetailFooterNote(
                    icon: needsAcceptance ? AssetIcons.triangleAlert : AssetIcons.circleCheck,
                    text: listPrice == null
                        ? l.salesNoListPriceNote
                        : needsAcceptance
                        ? l.salesBelowListNote(money(listPrice, widget.currency))
                        : l.salesListPriceNote(money(listPrice, widget.currency)),
                    iconColor: needsAcceptance ? AppColors.danger : AppColors.success700,
                  ),
                  // Stock: what can still be sold, and a warning when the quantity is more.
                  if (product.freeQty case final free?) ...[
                    const SizedBox(height: UISpace.space2),
                    DetailFooterNote(
                      icon: shortOfStock(_line) ? AssetIcons.triangleAlert : AssetIcons.packageCheck,
                      text: free <= 0
                          ? l.salesOutOfStockNote
                          : shortOfStock(_line)
                          ? l.salesShortOfStockNote('${qtyText(free)} ${product.uom}')
                          : l.salesInStockNote('${qtyText(free)} ${product.uom}'),
                      iconColor: shortOfStock(_line) ? AppColors.warning700 : AppColors.success700,
                    ),
                  ],
                  if (product.packings.isNotEmpty) ...[
                    const SizedBox(height: UISpace.space3),
                    PrimaryDropdownWidget<PackingUnit>(
                      labelText: l.salesPackingUnit,
                      value: _line.packing,
                      items: [
                        for (final p in product.packings) DropdownMenuItem(value: p, child: BodySmall(p.name)),
                      ],
                      onChanged: (p) => setState(() => _line = _line.copyWith(packing: () => p)),
                    ),
                    if (packs != null && _line.qty > 0) ...[
                      const SizedBox(height: UISpace.space1),
                      Caption(l.salesPacksCount(qtyText(packs), _line.packing!.name), color: AppColors.fgMuted),
                    ],
                  ],
                  const SizedBox(height: UISpace.space3),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _field(l.salesCommissionPercent, _commissionPercent, suffix: '%')),
                      const SizedBox(width: UISpace.space3),
                      Expanded(child: _field(l.salesCommissionUnit, _commissionUnit, prefix: '৳ ')),
                    ],
                  ),
                  const SizedBox(height: UISpace.space3),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _field(l.salesDiscAmount, _disc, prefix: '৳ ')),
                      const SizedBox(width: UISpace.space3),
                      Expanded(child: _field(l.salesFinalDisc, _finalDisc, prefix: '৳ ')),
                    ],
                  ),
                  const SizedBox(height: UISpace.space4),
                  DetailPaymentSummaryCard(
                    title: l.salesLineSummary,
                    rows: [
                      DetailSummaryRow(
                        label: l.salesGross,
                        note: '${qtyText(_line.qty)} × ${money(_line.unitPrice, widget.currency)}',
                        value: money(_line.gross, widget.currency),
                      ),
                      if (_line.discAmount + _line.finalDisc > 0)
                        DetailSummaryRow(
                          label: l.salesDiscount,
                          value: '− ${money(_line.discAmount + _line.finalDisc, widget.currency)}',
                          valueColor: AppColors.success700,
                        ),
                      if (_line.commission > 0)
                        DetailSummaryRow(label: l.salesCommission, value: money(_line.commission, widget.currency)),
                    ],
                    totalLabel: l.salesSubtotal,
                    total: money(_line.subtotal, widget.currency),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space2, UISpace.paddingM, UISpace.paddingM),
              child: Row(
                children: [
                  if (!widget.isNew) ...[
                    Expanded(
                      child: SecondaryButtonWidget(
                        text: l.salesRemove,
                        size: ButtonSize.lg,
                        onPressed: () => Navigator.of(context).pop(const LineRemoved()),
                      ),
                    ),
                    const SizedBox(width: UISpace.space3),
                  ],
                  Expanded(
                    flex: 2,
                    child: PrimaryButtonWidget(
                      text: widget.isNew ? l.salesAddToOrder : l.salesSaveLine,
                      size: ButtonSize.lg,
                      onPressed: _save,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
