import 'dart:async';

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

/// The trade-offer rules that apply to [productId] among [programs].
List<ProgramReward> offersFor(List<SalesProgram> programs, int productId) => [
  for (final p in programs) ...p.rewardsFor(productId),
];

/// An offer rule in words: "Buy 45+, 3 free for each 45 · [14-018] …" or "5% off from 10".
String offerRule(AppLocalizations l, ProgramReward r) {
  final unit = r.uom.isEmpty ? '' : ' ${r.uom}';
  if (!r.isFreeProduct) {
    final off = r.discountPercent > 0 ? '${qtyText(r.discountPercent)}%' : money(r.discountAmount);
    return l.salesOfferDiscountRule(off, '${qtyText(r.minQty)}$unit');
  }
  return l.salesOfferFreeRule(
    '${qtyText(r.eachQty > 0 ? r.eachQty : r.minQty)}$unit',
    qtyText(r.giftQty),
    r.freeProductName,
  );
}

/// The free quantity [qty] earns under [offers] (the best rule).
double freeEarned(List<ProgramReward> offers, double qty) =>
    offers.fold(0.0, (best, r) => r.freeFor(qty) > best ? r.freeFor(qty) : best);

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

  /// Trade-offer rules for the line's product.
  final List<ProgramReward> offers;

  const SalesLineTile({
    super.key,
    required this.line,
    required this.listPrice,
    required this.onTap,
    required this.onRemove,
    this.currency = 'BDT',
    this.offers = const [],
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
            if (line.commission > 0 ||
                line.discAmount > 0 ||
                line.finalDisc > 0 ||
                needsAcceptance ||
                shortOfStock(line) ||
                offers.isNotEmpty) ...[
              const SizedBox(height: UISpace.space2),
              Wrap(
                spacing: UISpace.space1Half,
                runSpacing: UISpace.space1Half,
                children: [
                  // Trade offer: the free quantity earned, or that there is an offer.
                  if (offers.isNotEmpty)
                    switch (freeEarned(offers, line.qty)) {
                      final free when free > 0 => DashboardTag.tone(
                        text: l.salesOfferEarned(qtyText(free)),
                        tone: DashboardTone.success,
                      ),
                      _ => DashboardTag.tone(text: l.salesOfferTag, tone: DashboardTone.info),
                    },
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
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    // 20 at a time: the next page loads as the list nears its end.
    _scroll.addListener(() {
      if (_scroll.hasClients && _scroll.position.pixels >= _scroll.position.maxScrollExtent - 300) {
        widget.cubit.loadMoreProducts();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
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
                  controller: _scroll,
                  padding: EdgeInsets.fromLTRB(
                    UISpace.paddingM,
                    UISpace.space2,
                    UISpace.paddingM,
                    MediaQuery.paddingOf(context).bottom + UISpace.space4,
                  ),
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  // One more row at the end while the next page loads.
                  itemCount: state.products.length + (state.moreProducts || state.loadingMoreProducts ? 1 : 0),
                  separatorBuilder: (_, _) => const SizedBox(height: UISpace.space2),
                  itemBuilder: (context, i) {
                    if (i >= state.products.length) {
                      return const Padding(
                        padding: EdgeInsets.all(UISpace.space4),
                        child: Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                          ),
                        ),
                      );
                    }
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
                                  // Trade offer on this product: its rule.
                                  if (offersFor(state.programs, product.id).firstOrNull case final offer?) ...[
                                    const SizedBox(height: UISpace.space1),
                                    DashboardTag.tone(
                                      text: '${l.salesOfferTag}: ${offerRule(l, offer)}',
                                      tone: DashboardTone.success,
                                      size: DashboardTagSize.small,
                                    ),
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

  /// Asks Odoo how its form fills the line in (price, commission, discounts, packing); the sheet
  /// puts that in every field the rep hasn't typed in, on opening and when quantity or packing
  /// change.
  final Future<OdooLineValues?> Function(OrderLineDraft line)? autoFill;

  /// The approved price's discount limit (Odoo's "Max Discount Limit"); null or 0: none set.
  final double? maxDiscount;

  /// Odoo's onchange for the line after a field changed (as the web: final discount worked out
  /// from commission and discount, a warning when commission comes before the unit price).
  final Future<LineChange?> Function(OrderLineDraft line, LineField field)? lineChange;

  /// Trade-offer rules for the product.
  final List<ProgramReward> offers;

  const LineEditorSheet({
    super.key,
    required this.line,
    required this.listPrice,
    required this.isNew,
    this.currency = 'BDT',
    this.autoFill,
    this.maxDiscount,
    this.lineChange,
    this.offers = const [],
  });

  static Future<LineEditResult?> show(
    BuildContext context, {
    required OrderLineDraft line,
    required double? listPrice,
    required bool isNew,
    String currency = 'BDT',
    Future<OdooLineValues?> Function(OrderLineDraft line)? autoFill,
    double? maxDiscount,
    Future<LineChange?> Function(OrderLineDraft line, LineField field)? lineChange,
    List<ProgramReward> offers = const [],
  }) => showSalesSheet<LineEditResult>(
    context,
    builder: (_) => LineEditorSheet(
      line: line,
      listPrice: listPrice,
      isNew: isNew,
      currency: currency,
      autoFill: autoFill,
      maxDiscount: maxDiscount,
      lineChange: lineChange,
      offers: offers,
    ),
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

  /// Fields the rep typed in: Odoo's values don't overwrite them.
  final Set<TextEditingController> _typed = {};

  /// Odoo is being asked; the wait before asking while the quantity is typed; the latest question.
  bool _filling = false;
  bool _filled = false;
  Timer? _fillDelay;
  int _fillRun = 0;

  @override
  void initState() {
    super.initState();
    _askOdoo(now: true);
  }

  Timer? _lineDelay;
  int _lineRun = 0;

  /// Odoo's checks on the line after the last change (red on the web).
  bool _commissionOutOfRange = false;
  bool _priceNotApproved = false;

  LineField? _fieldOf(TextEditingController c) => switch (c) {
    _ when identical(c, _price) => LineField.price,
    _ when identical(c, _commissionPercent) => LineField.commissionPercent,
    _ when identical(c, _commissionUnit) => LineField.commissionUnit,
    _ when identical(c, _disc) => LineField.discAmount,
    _ when identical(c, _finalDisc) => LineField.finalDisc,
    _ => null,
  };

  /// A commission, discount or price changed: as the web, Odoo works out the rest of the line
  /// (final discount…) and may warn. Offline the one rule known here is checked on the phone.
  void _askLine(TextEditingController c) {
    final field = _fieldOf(c);
    if (field == null) return;
    _lineDelay?.cancel();
    _lineDelay = Timer(const Duration(milliseconds: 500), () => _runLine(c, field));
  }

  Future<void> _runLine(TextEditingController c, LineField field) async {
    final run = ++_lineRun;
    final r = await widget.lineChange?.call(_line, field);
    if (!mounted || run != _lineRun) return;
    if (r == null) {
      _checkOnPhone(c, field);
      return;
    }
    setState(() {
      _commissionOutOfRange = r.commissionOutOfRange;
      _priceNotApproved = r.priceNotApproved;
      void put(TextEditingController t, double? v) {
        if (v == null) return;
        // The field being typed in stays, unless Odoo refused it (a warning).
        if (identical(t, c) && !r.hasWarning) return;
        if (_value(t.text) != v) t.text = _text(v);
      }

      // Odoo refused the change outright (its error dialog): the value typed is undone.
      if (r.hasWarning && r.values == const OdooLineValues()) c.text = '';
      if ((r.values.price ?? 0) > 0 && _value(_price.text) <= 0) put(_price, r.values.price);
      put(_commissionPercent, r.values.commissionPercent);
      put(_commissionUnit, r.values.commissionUnit);
      put(_disc, r.values.discAmount);
      put(_finalDisc, r.values.finalDisc);
      _line = _line.copyWith(
        unitPrice: _value(_price.text),
        commissionPercent: _value(_commissionPercent.text),
        commissionUnit: _value(_commissionUnit.text),
        discAmount: _value(_disc.text),
        finalDisc: _value(_finalDisc.text),
      );
    });
    if (r.hasWarning) await _warn(r.warningTitle, r.warningMessage!);
  }

  /// Without Odoo: commission needs the unit price first, as the web says.
  void _checkOnPhone(TextEditingController c, LineField field) {
    final commission = field == LineField.commissionPercent || field == LineField.commissionUnit;
    if (!commission || _value(c.text) <= 0 || _value(_price.text) > 0) return;
    final l = AppLocalizations.of(context)!;
    setState(() {
      c.text = '';
      _changed();
    });
    _warn(l.salesPriceFirstTitle, l.salesPriceFirstMessage);
  }

  /// The web's warning dialog.
  Future<void> _warn(String? title, String message) => showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text((title ?? '').trim().isEmpty ? AppLocalizations.of(context)!.salesOdooSays : title!),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.of(dialog).pop(), child: Text(AppLocalizations.of(context)!.okay)),
      ],
    ),
  );

  @override
  void dispose() {
    _lineDelay?.cancel();
    _fillDelay?.cancel();
    for (final c in [_qty, _price, _commissionPercent, _commissionUnit, _disc, _finalDisc]) {
      c.dispose();
    }
    super.dispose();
  }

  void _askOdoo({bool now = false}) {
    if (widget.autoFill == null) return;
    _fillDelay?.cancel();
    _fillDelay = Timer(now ? Duration.zero : const Duration(milliseconds: 600), _fill);
  }

  /// Puts Odoo's price, commission and discounts in the fields the rep hasn't typed in. A new line
  /// without a quantity yet is asked for 1.
  Future<void> _fill() async {
    final run = ++_fillRun;
    setState(() => _filling = true);
    final asked = _line.qty > 0 ? _line : _line.copyWith(qty: 1);
    final v = await widget.autoFill!(asked);
    if (!mounted || run != _fillRun) return;
    setState(() {
      _filling = false;
      if (v == null) return;
      _filled = true;
      void put(TextEditingController c, double? value) {
        // A 0 from Odoo is "nothing to say": it doesn't empty a field.
        if (value != null && value > 0 && !_typed.contains(c)) c.text = _text(value);
      }

      put(_price, v.price);
      put(_commissionPercent, v.commissionPercent);
      put(_commissionUnit, v.commissionUnit);
      put(_disc, v.discAmount);
      put(_finalDisc, v.finalDisc);
      final packing = v.packingId == null ? null : _line.product.packings.where((p) => p.id == v.packingId).firstOrNull;
      _line = _line.copyWith(
        packing: packing == null ? null : () => packing,
        unitPrice: _value(_price.text),
        commissionPercent: _value(_commissionPercent.text),
        commissionUnit: _value(_commissionUnit.text),
        discAmount: _value(_disc.text),
        finalDisc: _value(_finalDisc.text),
      );
    });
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

  /// One number box. Every box has the same end mark (unit, ৳, %) in the same slot with the same
  /// size limits, so boxes side by side are the same height whatever they show. ([prefix] is
  /// shown in that slot too.)
  Widget _field(
    String label,
    TextEditingController controller, {
    String? prefix,
    String? suffix,
    bool mandatory = false,
    bool readOnly = false,
  }) {
    final mark = suffix ?? prefix?.trim();
    return CompactTextFieldWidget(
      controller: controller,
      labelText: label,
      isRequired: mandatory,
      readOnly: readOnly,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: _number,
      textInputAction: TextInputAction.next,
      onChanged: (_) {
        _typed.add(controller);
        _changed();
        // Odoo's price, commission and discount can follow the quantity; the rest of the line
        // follows commission, discount and price (Odoo's line onchange).
        if (identical(controller, _qty)) {
          _askOdoo();
        } else {
          _askLine(controller);
        }
      },
      suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40, maxHeight: 40),
      suffixIcon: Padding(
        padding: const EdgeInsets.only(right: UISpace.space3),
        child: Center(widthFactor: 1, heightFactor: 1, child: Caption(mark ?? '', color: AppColors.fgMuted)),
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
              // Room on top for the first boxes' labels: once a box has a value its label floats
              // up over the border, and with no padding the scroll view cut it off.
              padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space3, UISpace.paddingM, UISpace.space3),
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
                  if (_filling) ...[
                    const SizedBox(height: UISpace.space2),
                    const LinearProgressIndicator(minHeight: 2),
                  ] else if (_filled) ...[
                    const SizedBox(height: UISpace.space1),
                    Caption(l.salesAutoFromOdoo, color: AppColors.fgMuted),
                  ],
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
                  // Odoo's own checks, as the web marks them red.
                  if (_priceNotApproved) ...[
                    const SizedBox(height: UISpace.space2),
                    DetailFooterNote(icon: AssetIcons.triangleAlert, text: l.salesPriceNotApproved, iconColor: AppColors.danger),
                  ],
                  if (_commissionOutOfRange) ...[
                    const SizedBox(height: UISpace.space2),
                    DetailFooterNote(icon: AssetIcons.triangleAlert, text: l.salesCommissionOutOfRange, iconColor: AppColors.danger),
                  ],
                  // Trade offer: the rule, and what this quantity earns (Odoo adds the free line on
                  // saving).
                  for (final offer in widget.offers.take(2)) ...[
                    const SizedBox(height: UISpace.space2),
                    DetailFooterNote(
                      icon: AssetIcons.gift,
                      text: [
                        offerRule(l, offer),
                        if (offer.freeFor(_line.qty) > 0)
                          l.salesOfferYouGet(qtyText(offer.freeFor(_line.qty)))
                        else if (offer.minQty > _line.qty)
                          l.salesOfferNeedMore(qtyText(offer.minQty - _line.qty)),
                      ].join(' · '),
                      iconColor: offer.freeFor(_line.qty) > 0 ? AppColors.success700 : AppColors.fgMuted,
                    ),
                  ],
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
                      onChanged: (p) {
                        setState(() => _line = _line.copyWith(packing: () => p));
                        _askOdoo();
                      },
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
                  if (widget.maxDiscount case final max? when max > 0) ...[
                    Caption(l.salesMaxDiscount(qtyText(max)), color: AppColors.fgMuted),
                    const SizedBox(height: UISpace.space1),
                  ],
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _field(l.salesDiscAmount, _disc, prefix: '৳ ')),
                      const SizedBox(width: UISpace.space3),
                      // Readonly as on the web: Odoo works it out from commission and discount.
                      Expanded(child: _field(l.salesFinalDisc, _finalDisc, prefix: '৳ ', readOnly: true)),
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
