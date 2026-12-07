import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/common/domain/entities/list_query_options.dart';
import 'package:secondary_sales/core/di/service_locator.dart';
import 'package:secondary_sales/core/error/error_text.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/routes/app_routes.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:secondary_sales/features/secondary_order/presentation/cubit/so_cart_cubit.dart';
import 'package:secondary_sales/features/secondary_order/presentation/pages/so_review_page.dart';
import 'package:secondary_sales/features/secondary_order/presentation/widgets/so_catalogue_widgets.dart';
import 'package:secondary_sales/features/secondary_order/presentation/widgets/so_offer_sheet.dart';
import 'package:secondary_sales/features/secondary_order/presentation/widgets/so_widgets.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// Secondary order, the catalogue for one outlet, laid out as the sales order screen: the
/// Products / Selected switch, the search with the filter button, then the categories as cards that
/// open to their products — trade price, stock, MSL and offer on each, the stepper and the pack
/// beside it. "Review order (৳…)" sits at the bottom once anything is picked.
class SoProductsPage extends StatefulWidget {
  final Outlet outlet;

  const SoProductsPage({super.key, required this.outlet});

  @override
  State<SoProductsPage> createState() => _SoProductsPageState();
}

class _SoProductsPageState extends State<SoProductsPage> {
  late final SoCartCubit _cubit = sl<SoCartCubit>(param1: widget.outlet)..start();
  final _search = TextEditingController();
  Timer? _debounce;

  static const int _catalogueTab = 0;
  static const int _selectedTab = 1;

  /// The filter keys and values, as the common filter sheet reads and writes them.
  static const String _stockKey = 'stock';
  static const String _offerKey = 'offer';
  static const String _mslKey = 'msl';

  int _tab = _catalogueTab;
  final Set<int> _expanded = {};
  Map<String, String> _filters = const {};

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _cubit.close();
    super.dispose();
  }

  // --- Search and filters ---------------------------------------------------

  void _onSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _cubit.searchFor(text));
  }

  void _clearSearch() {
    _debounce?.cancel();
    _search.clear();
    FocusScope.of(context).unfocus();
    _cubit.searchFor('');
  }

  /// What the catalogue can be narrowed by, for the common filter sheet: stock, trade offer, MSL.
  List<FilterFieldOption> _filterOptions(AppLocalizations l) => [
    FilterFieldOption(
      key: _stockKey,
      label: l.soFilterStock,
      type: FilterFieldType.dropdown,
      values: [
        FilterValueOption(label: l.soInStock, value: 'in'),
        FilterValueOption(label: l.soOutOfStock, value: 'out'),
      ],
    ),
    FilterFieldOption(
      key: _offerKey,
      label: l.soFilterOffer,
      type: FilterFieldType.dropdown,
      values: [
        FilterValueOption(label: l.soWithOffer, value: 'yes'),
        FilterValueOption(label: l.soNoOffer, value: 'no'),
      ],
    ),
    FilterFieldOption(
      key: _mslKey,
      label: l.soMsl,
      type: FilterFieldType.dropdown,
      values: [
        FilterValueOption(label: l.soMslOnly, value: 'yes'),
        FilterValueOption(label: l.soNonMsl, value: 'no'),
      ],
    ),
  ];

  Future<void> _openFilters() async {
    FocusScope.of(context).unfocus();
    final picked = await ListFilterSheet.show(
      context,
      options: _filterOptions(AppLocalizations.of(context)!),
      current: _filters,
    );
    if (picked == null || !mounted) return;
    setState(() => _filters = Map.unmodifiable(picked));
  }

  void _clearAll() {
    setState(() => _filters = const {});
    _clearSearch();
  }

  bool _passes(SoProduct product) {
    bool matches(String key, bool value) => switch (_filters[key]) {
      null => true,
      'in' || 'yes' => value,
      _ => !value,
    };
    return matches(_stockKey, product.stock > 0) &&
        matches(_offerKey, product.offer != null) &&
        matches(_mslKey, product.msl);
  }

  void _onTabChanged(int index) {
    FocusScope.of(context).unfocus();
    setState(() => _tab = index);
  }

  void _toggle(int categoryId) =>
      setState(() => _expanded.contains(categoryId) ? _expanded.remove(categoryId) : _expanded.add(categoryId));

  // --- Cart -------------------------------------------------------------------

  Future<void> _typeQty(SoProduct product, SoCartState state) async {
    final pack = state.packOf(product);
    final result = await QtyInputDialog.show(
      context: context,
      productName: product.name,
      currentQty: state.qtyOf(product),
      maxQty: product.stockIn(pack),
      unit: pack.name,
    );
    if (result != null) _cubit.setQty(product, result.qty);
  }

  void _review(SoCartState state) {
    final over = state.overStock;
    if (over.isNotEmpty) {
      AppSnackBar.showWarning(
        context: context,
        message: AppLocalizations.of(context)!.soOverStockSubmit(over.map((l) => l.product.name).join(', ')),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: AppRoutes.soReview),
        builder: (_) => BlocProvider.value(value: _cubit, child: const SoReviewPage()),
      ),
    );
  }

  /// Leaving with products in the cart asks first.
  Future<bool> _confirmLeave() async {
    if (_cubit.state.cart.isEmpty) return true;
    final l = AppLocalizations.of(context)!;
    final leave = await ConfirmActionDialog.show(
      context: context,
      icon: Icons.remove_shopping_cart_outlined,
      title: l.soLeaveTitle,
      message: l.soLeaveMessage,
      confirmText: l.soLeaveConfirm,
      discardText: l.cancel,
    );
    return leave ?? false;
  }

  Future<void> _changeOutlet() async {
    final navigator = Navigator.of(context);
    if (await _confirmLeave()) navigator.pushReplacementNamed(AppRoutes.soOutlets);
  }

  // --- Build ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return BlocBuilder<SoCartCubit, SoCartState>(
      bloc: _cubit,
      builder: (context, state) => PopScope(
        canPop: state.cart.isEmpty,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          final navigator = Navigator.of(context);
          if (await _confirmLeave()) navigator.pop();
        },
        child: Scaffold(
          backgroundColor: AppColors.bg,
          appBar: PrimaryAppBarWidget(
            title: l.soNewTitle,
            subtitle: [state.outlet.name, if (state.outlet.code.isNotEmpty) state.outlet.code].join(' · '),
            actions: [
              IconButton(
                tooltip: l.soChangeOutlet,
                icon: const Icon(Icons.storefront_outlined, color: AppColors.primary),
                onPressed: _changeOutlet,
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.paddingM, UISpace.paddingM, 0),
                child: DashboardSegmentedControl(
                  labels: [l.soProductsTab(state.products.length), l.soSelectedTab(state.lineCount)],
                  selected: _tab,
                  onSelected: _onTabChanged,
                  equalLabelSize: true,
                ),
              ),
              if (_tab == _catalogueTab)
                SearchFieldWidget<void>(
                  controller: _search,
                  hintText: l.soProductSearchHint,
                  onChanged: _onSearch,
                  onSubmitted: _cubit.searchFor,
                  onClear: _clearSearch,
                  trailing: SearchFilterButton(active: _filters.isNotEmpty, onTap: _openFilters),
                ),
              Expanded(
                child: _tab != _selectedTab
                    ? SearchListColumn(
                        criteria: _activeBar(l, state),
                        list: RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: _cubit.loadProducts,
                          child: _catalogue(l, state),
                        ),
                      )
                    : _selected(l, state),
              ),
              if (state.cart.isNotEmpty)
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(UISpace.paddingM),
                    child: PrimaryButtonWidget(
                      width: double.infinity,
                      text: l.soReviewOrderBtn(money(state.pricing.net)),
                      onPressed: () => _review(state),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The search and filters in force as chips, each with a ✕, and "Clear all"; null while nothing
  /// is applied.
  Widget? _activeBar(AppLocalizations l, SoCartState state) {
    final chips = <AppFilterChip>[
      if (state.search.isNotEmpty)
        AppFilterChip(icon: Icons.search_rounded, label: '"${state.search}"', onRemove: _clearSearch),
      ...ListFilterSheet.activeChips(
        options: _filterOptions(l),
        values: _filters,
        onRemove: (keys) =>
            setState(() => _filters = Map.unmodifiable({..._filters}..removeWhere((key, _) => keys.contains(key)))),
      ),
    ];
    if (chips.isEmpty) return null;
    return Padding(
      padding: const EdgeInsets.only(top: UISpace.space1),
      child: AppFilterChipBar(chips: chips, clearLabel: l.clearFilters, onClearAll: _clearAll),
    );
  }

  Widget _catalogue(AppLocalizations l, SoCartState state) {
    if (state.loading && state.products.isEmpty) return const SkeletonList();
    if (state.failure != null && state.products.isEmpty) {
      return SoMessageView(
        message: ErrorText.ofFailure(l, state.failure!),
        icon: Icons.error_outline_rounded,
        action: GhostButtonWidget(text: l.retry, size: ButtonSize.sm, onPressed: _cubit.loadProducts),
      );
    }

    final searching = state.search.isNotEmpty || _filters.isNotEmpty;
    final groups = [
      for (final category in state.categories)
        (category, [for (final p in state.products) if (p.categoryId == category.id && _passes(p)) p]),
    ].where((g) => !searching || g.$2.isNotEmpty).toList();

    if (groups.isEmpty) return SoMessageView(message: l.soNoProducts, icon: Icons.inventory_2_outlined);

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(UISpace.paddingM, 0, UISpace.paddingM, UISpace.space20),
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final (category, products) = groups[index];
        // While searching or filtering, every category with a match is open.
        final open = searching || _expanded.contains(category.id);
        return SoCategoryCard(
          categoryName: category.name,
          itemCount: searching ? products.length : category.productCount,
          selectedCount: products.where((p) => state.cart.containsKey(p.id)).length,
          isExpanded: open,
          onTap: () => _toggle(category.id),
          body: products.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(UISpace.paddingM),
                  child: Center(child: BodySmall(l.soNoProductsBody, color: AppColors.fgMuted)),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < products.length; i++)
                      _row(l, state, products[i], showBottomBorder: i < products.length - 1),
                  ],
                ),
        );
      },
    );
  }

  /// The Selected tab: the cart, each line removable.
  Widget _selected(AppLocalizations l, SoCartState state) {
    final lines = state.lines;
    if (lines.isEmpty) return SoMessageView(message: l.soNoSelected, icon: Icons.shopping_cart_outlined);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space3, UISpace.paddingM, UISpace.space20),
      children: [
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: const BoxDecoration(color: AppColors.bgDefault, borderRadius: UIRadius.md),
          child: Column(
            children: [
              for (var i = 0; i < lines.length; i++)
                _row(l, state, lines[i].product, showBottomBorder: i < lines.length - 1, removable: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(AppLocalizations l, SoCartState state, SoProduct product, {bool showBottomBorder = true, bool removable = false}) {
    final pack = state.packOf(product);
    final qty = state.qtyOf(product);
    final inCart = qty > 0;
    final stock = product.stockIn(pack);
    final outOfStock = product.stock <= 0;
    final overStock = inCart && state.cart[product.id]!.overStock;
    final atStock = qty >= stock;
    final offer = product.offer;

    return SoProductRow(
      name: product.name,
      meta: [
        SoRowMeta(l.soTpPer(money(product.tpFor(pack)), pack.name), style: SoRowMetaStyle.emphasis),
        SoRowMeta(l.soMrp(money(product.mrp * pack.factor))),
        SoRowMeta(
          outOfStock ? l.soOutOfStock : l.soStock(qtyText(stock), pack.name),
          style: outOfStock || atStock ? SoRowMetaStyle.warning : SoRowMetaStyle.normal,
        ),
      ],
      statusBadge: outOfStock
          ? SoRowStatusBadge(
              text: l.soOutOfStock,
              icon: Icons.block_rounded,
              background: AppColors.danger50,
              ink: AppColors.danger700,
            )
          : null,
      qtyControl: SoQtyStepper(
        quantity: qty,
        atLimit: overStock,
        onDecrement: () => _cubit.setQty(product, qty - 1),
        onIncrement: outOfStock || atStock ? null : () => _cubit.setQty(product, qty + 1),
        onQtyTap: outOfStock ? null : () => _typeQty(product, state),
      ),
      packControl: SoPackDropdown(
        options: [
          for (final p in product.packs) SoPackOption(id: p.id, name: p.name, priceLabel: money(product.tpFor(p))),
        ],
        selectedId: pack.id,
        isActive: inCart,
        onChanged: (id) => _cubit.setPack(product, product.packs.firstWhere((p) => p.id == id)),
      ),
      trailingAction: offer == null
          ? null
          : SoOfferButton(
              tooltip: offerText(l, offer),
              onTap: () => SoOfferSheet.show(context, product: product, offer: offer, line: state.cart[product.id]),
            ),
      footerNote: overStock ? l.soOverStock : null,
      showBottomBorder: showBottomBorder,
      onRemove: removable ? () => _cubit.remove(product.id) : null,
      removeLabel: removable ? l.soRemove : null,
    );
  }
}
