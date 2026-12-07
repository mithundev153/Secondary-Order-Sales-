import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:primary_order/core/di/service_locator.dart';
import 'package:primary_order/core/error/error_text.dart';
import 'package:primary_order/core/presentation/smart/smart.dart';
import 'package:primary_order/core/routes/app_routes.dart';
import 'package:primary_order/core/theme/app_colors.dart';
import 'package:primary_order/core/utils/ui_spacing.dart';
import 'package:primary_order/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:primary_order/features/secondary_order/presentation/cubit/so_cart_cubit.dart';
import 'package:primary_order/features/secondary_order/presentation/pages/so_outlet_picker_page.dart';
import 'package:primary_order/features/secondary_order/presentation/pages/so_review_page.dart';
import 'package:primary_order/features/secondary_order/presentation/widgets/so_widgets.dart';
import 'package:primary_order/l10n/app_localizations.dart';

/// New order, step 2: pick products for the outlet — by category or search — with pack and
/// quantity. Each card shows the trade price, the stock and the trade offer. The cart rides along
/// at the bottom.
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

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _cubit.close();
    super.dispose();
  }

  void _onSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _cubit.searchFor(text));
  }

  Future<void> _review() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: AppRoutes.soReview),
      builder: (_) => BlocProvider.value(value: _cubit, child: const SoReviewPage()),
    ),
  );

  /// Leaving with products in the cart asks first.
  Future<bool> _confirmLeave() async {
    if (_cubit.state.cart.isEmpty) return true;
    final l = AppLocalizations.of(context)!;
    final leave = await SmartDialog.confirm(
      context: context,
      icon: Icons.remove_shopping_cart_outlined,
      tone: SmartTone.danger,
      title: l.soLeaveTitle,
      message: l.soLeaveMessage,
      confirmText: l.soLeaveConfirm,
      cancelText: l.cancel,
    );
    return leave ?? false;
  }

  Future<void> _changeOutlet() async {
    final navigator = Navigator.of(context);
    if (await _confirmLeave()) navigator.pushReplacementNamed(AppRoutes.soOutlets);
  }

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
          appBar: SmartAppBar(title: l.soNewTitle, subtitle: l.soStepProducts),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space3, UISpace.paddingM, 0),
                child: SoOutletCard(outlet: state.outlet, onChange: _changeOutlet),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space3, UISpace.paddingM, 0),
                child: SmartTextField(
                  controller: _search,
                  hint: l.soProductSearchHint,
                  prefixIcon: Icons.search_rounded,
                  textInputAction: TextInputAction.search,
                  onChanged: _onSearch,
                  onSubmitted: _cubit.searchFor,
                ),
              ),
              _CategoryStrip(categories: state.categories, selected: state.categoryId, onSelected: _cubit.selectCategory),
              Expanded(child: _products(l, state)),
            ],
          ),
          bottomNavigationBar: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, animation) => SizeTransition(sizeFactor: animation, child: child),
            child: state.cart.isEmpty
                ? const SizedBox.shrink()
                : SoCartBar(
                    lineCount: state.lineCount,
                    totalQty: state.totalQty,
                    total: state.pricing.net,
                    buttonLabel: l.soReviewButton,
                    buttonIcon: Icons.arrow_forward_rounded,
                    onPressed: _review,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _products(AppLocalizations l, SoCartState state) {
    if (state.loading && state.products.isEmpty) return const Center(child: CircularProgressIndicator());
    if (state.failure != null && state.products.isEmpty) {
      return SmartErrorState(message: ErrorText.ofFailure(l, state.failure!), onRetry: _cubit.loadProducts);
    }
    if (state.products.isEmpty) {
      return SmartEmptyState(icon: Icons.inventory_2_outlined, title: l.soNoProducts, message: l.soNoProductsBody);
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _cubit.loadProducts,
      child: AnimatedOpacity(
        opacity: state.loading ? 0.55 : 1,
        duration: const Duration(milliseconds: 180),
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space2, UISpace.paddingM, UISpace.space8),
          itemCount: state.products.length,
          separatorBuilder: (_, _) => const SizedBox(height: UISpace.space3),
          itemBuilder: (context, index) {
            final product = state.products[index];
            return _ProductCard(
              product: product,
              pack: state.packOf(product),
              qty: state.qtyOf(product),
              onPack: (pack) => _cubit.setPack(product, pack),
              onQty: (qty) => _cubit.setQty(product, qty),
            );
          },
        ),
      ),
    );
  }
}

/// "All" and each category, as raised pills that scroll sideways.
class _CategoryStrip extends StatelessWidget {
  final List<SoCategory> categories;
  final int? selected;
  final ValueChanged<int?> onSelected;

  const _CategoryStrip({required this.categories, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    if (categories.isEmpty) return const SizedBox(height: UISpace.space3);

    Widget pill(String label, int? id, {int? count}) {
      final on = id == selected;
      return SmartPressable(
        onTap: () => onSelected(id),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: UISpace.space4, vertical: UISpace.space2),
          decoration: BoxDecoration(
            gradient: on ? Smart3D.surface(AppColors.primary) : Smart3D.surface(AppColors.bgDefault),
            borderRadius: UIRadius.pill,
            border: Border.all(color: on ? AppColors.brand700 : AppColors.borderDefault),
            boxShadow: on ? Smart3D.glow(AppColors.primary, alpha: 0.3, blur: 10) : Smart3D.shadow(SmartDepth.low),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: text.labelLarge?.copyWith(fontWeight: FontWeight.w700, color: on ? Colors.white : AppColors.fgDefault),
              ),
              if (count != null) ...[
                const SizedBox(width: UISpace.space1Half),
                Text('$count', style: text.labelMedium?.copyWith(color: on ? Colors.white70 : AppColors.fgMuted)),
              ],
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: 60,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: UISpace.paddingM, vertical: UISpace.space3),
        children: [
          pill(l.allFilter, null),
          for (final category in categories) ...[
            const SizedBox(width: UISpace.space2),
            pill(category.name, category.id, count: category.productCount),
          ],
        ],
      ),
    );
  }
}

/// A product: badge, name, code, MRP, MSL tag and offer; the TP of the picked pack; the stock;
/// the packs and − qty +. Out of stock it can't be added; in the cart it is raised with a brand
/// edge and shows its line amount — in red when it asks for more than the stock.
class _ProductCard extends StatelessWidget {
  final SoProduct product;
  final SoPack pack;
  final double qty;
  final ValueChanged<SoPack> onPack;
  final ValueChanged<double> onQty;

  const _ProductCard({required this.product, required this.pack, required this.qty, required this.onPack, required this.onQty});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final inCart = qty > 0;
    final price = product.tpFor(pack);
    final outOfStock = product.stock <= 0;
    final overStock = qty * pack.factor > product.stock;
    final offer = product.offer;

    return Opacity(
      opacity: outOfStock && !inCart ? 0.6 : 1,
      child: SmartCard(
        accent: overStock ? SmartTone.danger : (inCart ? SmartTone.brand : null),
        depth: inCart ? SmartDepth.high : SmartDepth.mid,
        padding: const EdgeInsets.all(UISpace.space3Half),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SoProductBadge(name: product.name, categoryId: product.categoryId),
                const SizedBox(width: UISpace.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault),
                      ),
                      const SizedBox(height: UISpace.space0),
                      Text(
                        '${product.code} · ${l.soMrp(money(product.mrp))}',
                        style: text.bodySmall?.copyWith(color: AppColors.fgMuted),
                      ),
                      if (offer != null || product.msl) ...[
                        const SizedBox(height: UISpace.space1),
                        Wrap(
                          spacing: UISpace.space1Half,
                          runSpacing: UISpace.space1,
                          children: [
                            if (product.msl) SmartStatusChip(label: l.soMsl, tone: SmartTone.info),
                            if (offer != null) SoOfferChip(label: offerText(l, offer)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: UISpace.space2),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      money(price),
                      style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: AppColors.primary),
                    ),
                    Text(l.soPerPack(pack.name), style: text.labelSmall?.copyWith(color: AppColors.fgMuted)),
                    const SizedBox(height: UISpace.space1),
                    Text(
                      outOfStock ? l.soOutOfStock : l.soStock(qtyText(product.stockIn(pack)), pack.name),
                      style: text.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: outOfStock || overStock ? AppColors.danger : AppColors.success,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: UISpace.space3),
            Row(
              children: [
                Expanded(child: SoPackPicker(packs: product.packs, selected: pack, onSelected: onPack)),
                const SizedBox(width: UISpace.space2),
                if (outOfStock && !inCart)
                  SmartStatusChip(label: l.soOutOfStock, tone: SmartTone.danger)
                else
                  SoQtyStepper(value: qty, onChanged: onQty),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child: inCart
                  ? Padding(
                      padding: const EdgeInsets.only(top: UISpace.space2Half),
                      child: Row(
                        children: [
                          Icon(
                            overStock ? Icons.warning_amber_rounded : Icons.shopping_cart_checkout_rounded,
                            size: 16,
                            color: overStock ? AppColors.danger : AppColors.primary,
                          ),
                          const SizedBox(width: UISpace.space1Half),
                          Expanded(
                            child: Text(
                              overStock ? l.soOverStock : '${qtyText(qty)} ${pack.name} × ${money(price)}',
                              style: text.bodySmall?.copyWith(color: overStock ? AppColors.danger : AppColors.fgMuted),
                            ),
                          ),
                          Text(
                            money(price * qty),
                            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}
