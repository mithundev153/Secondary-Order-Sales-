import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/common/domain/entities/list_query_options.dart';
import 'package:secondary_sales/core/di/service_locator.dart';
import 'package:secondary_sales/core/error/error_text.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/routes/app_routes.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/date_time_helper.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:secondary_sales/features/secondary_order/presentation/cubit/secondary_orders_cubit.dart';
import 'package:secondary_sales/features/secondary_order/presentation/widgets/so_widgets.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// My secondary orders as a page of its own (from the confirm page).
class SecondaryOrdersPage extends StatefulWidget {
  const SecondaryOrdersPage({super.key});

  @override
  State<SecondaryOrdersPage> createState() => _SecondaryOrdersPageState();
}

class _SecondaryOrdersPageState extends State<SecondaryOrdersPage> {
  late final SecondaryOrdersCubit _cubit = sl<SecondaryOrdersCubit>()..load();

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _newOrder() async {
    await Navigator.of(context).pushNamed(AppRoutes.soOutlets);
    if (mounted) await _cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return BlocBuilder<SecondaryOrdersCubit, SecondaryOrdersState>(
      bloc: _cubit,
      buildWhen: (previous, current) => previous.orders.length != current.orders.length,
      builder: (context, state) => Scaffold(
        backgroundColor: AppColors.bg,
        appBar: PrimaryAppBarWidget(title: l.soOrdersTitle, subtitle: l.soOrdersCount(state.orders.length)),
        // Closes to its icon while the list scrolls down, opens again on the way back up.
        body: ScrollCollapsingFab(
          icon: Icons.add_shopping_cart_rounded,
          label: l.soNewTitle,
          onPressed: _newOrder,
          child: SecondaryOrdersView(cubit: _cubit),
        ),
      ),
    );
  }
}

/// The order list, as the order history screen: the search pill with the filter button beside it
/// (the button opens the common filter sheet: status and date range), the search and filters in force as chips with "Clear all",
/// then the orders as one grouped card — number, outlet, date, products, value and status. Only the
/// list scrolls; the header, search and chips stay put. A tap opens the order.
///
/// Used by [SecondaryOrdersPage] and by the Orders tab of the main screen.
class SecondaryOrdersView extends StatefulWidget {
  final SecondaryOrdersCubit cubit;

  /// Above the search, e.g. the tab's own title.
  final Widget? header;
  final EdgeInsetsGeometry padding;

  const SecondaryOrdersView({
    super.key,
    required this.cubit,
    this.header,
    this.padding = const EdgeInsets.fromLTRB(
      UISpace.paddingM,
      UISpace.space3,
      UISpace.paddingM,
      ScrollCollapsingFab.clearance,
    ),
  });

  static Future<void> openOrder(BuildContext context, SecondaryOrdersCubit cubit, SecondaryOrder order) async {
    final changed = await Navigator.of(context).pushNamed(AppRoutes.soDetail, arguments: order.id);
    if (changed == true) await cubit.load();
  }

  @override
  State<SecondaryOrdersView> createState() => _SecondaryOrdersViewState();
}

class _SecondaryOrdersViewState extends State<SecondaryOrdersView> {
  /// The gap between the rows of the grouped card.
  static const double _rowGap = 2;

  late final _search = TextEditingController(text: widget.cubit.state.search);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// The filters the common sheet offers: status (a dropdown) and a date range.
  List<FilterFieldOption> _filterOptions(AppLocalizations l) => [
    FilterFieldOption(
      key: SecondaryOrdersState.statusKey,
      label: l.soStatus,
      type: FilterFieldType.dropdown,
      values: [
        for (final status in SecondaryOrderStatus.values)
          FilterValueOption(label: soStatusLabel(l, status).$1, value: status.name),
      ],
    ),
    FilterFieldOption(key: SecondaryOrdersState.fromKey, label: l.soFromDate, type: FilterFieldType.date),
    FilterFieldOption(key: SecondaryOrdersState.toKey, label: l.soToDate, type: FilterFieldType.date),
  ];

  Future<void> _openFilter(SecondaryOrdersState state) async {
    FocusScope.of(context).unfocus();
    final picked = await ListFilterSheet.show(
      context,
      options: _filterOptions(AppLocalizations.of(context)!),
      current: state.filterValues,
    );
    if (picked == null || !mounted) return;
    widget.cubit.applyFilters(picked);
  }

  void _clearSearch() {
    _search.clear();
    FocusScope.of(context).unfocus();
    widget.cubit.searchFor('');
  }

  void _clearAll() {
    _clearSearch();
    widget.cubit.applyFilters(const {});
  }

  BorderRadius _radius(int index, int count) {
    const corner = Radius.circular(UIRadius.radiusLg);
    if (count == 1) return UIRadius.lg;
    if (index == 0) return const BorderRadius.vertical(top: corner);
    if (index == count - 1) return const BorderRadius.vertical(bottom: corner);
    return BorderRadius.zero;
  }

  /// The search and filters in force as chips, or null while nothing is applied.
  Widget? _activeBar(AppLocalizations l, SecondaryOrdersState state) {
    final values = state.filterValues;
    final chips = <AppFilterChip>[
      if (state.search.isNotEmpty)
        AppFilterChip(icon: Icons.search_rounded, label: '"${state.search}"', onRemove: _clearSearch),
      ...ListFilterSheet.activeChips(
        options: _filterOptions(l),
        values: values,
        onRemove: (keys) => widget.cubit.applyFilters({...values}..removeWhere((key, _) => keys.contains(key))),
      ),
    ];
    if (chips.isEmpty) return null;
    return Padding(
      padding: const EdgeInsets.only(top: UISpace.space2),
      child: AppFilterChipBar(
        chips: chips,
        clearLabel: l.clearFilters,
        onClearAll: _clearAll,
        padding: EdgeInsets.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cubit = widget.cubit;

    // The header, the search and the chips stay put; only the list under them scrolls.
    final padding = widget.padding.resolve(Directionality.of(context));

    return BlocBuilder<SecondaryOrdersCubit, SecondaryOrdersState>(
      bloc: cubit,
      builder: (context, state) {
        final shown = state.shown;
        final bar = _activeBar(l, state);
        final listPadding = EdgeInsets.fromLTRB(padding.left, 0, padding.right, padding.bottom);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(padding.left, padding.top, padding.right, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ?widget.header,
                  SearchFieldWidget<void>(
                    controller: _search,
                    hintText: l.soOrdersSearchHint,
                    padding: EdgeInsets.zero,
                    onChanged: cubit.searchFor,
                    onSubmitted: cubit.searchFor,
                    onClear: _clearSearch,
                    trailing: SearchFilterButton(active: state.hasFilters, onTap: () => _openFilter(state)),
                  ),
                  ?bar,
                  const SizedBox(height: UISpace.space3),
                  if (shown.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: UISpace.space2),
                      child: Caption(l.soOrdersFound(shown.length), color: AppColors.fgMuted),
                    ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: cubit.load,
                child: switch (state) {
                  _ when state.loading && state.orders.isEmpty => ListView.separated(
                    physics: const NeverScrollableScrollPhysics(),
                    padding: listPadding,
                    itemCount: 5,
                    separatorBuilder: (_, _) => const SizedBox(height: UISpace.space2),
                    itemBuilder: (_, _) => const SkeletonListCard(),
                  ),
                  _ when state.failure != null && state.orders.isEmpty => ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: listPadding,
                    children: [
                      _Message(
                        icon: Icons.error_outline_rounded,
                        color: AppColors.danger,
                        text: ErrorText.ofFailure(l, state.failure!),
                        action: PrimaryButtonWidget(text: l.retry, size: ButtonSize.md, onPressed: cubit.load),
                      ),
                    ],
                  ),
                  _ when shown.isEmpty => ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: listPadding,
                    children: [
                      _Message(
                        icon: Icons.receipt_long_outlined,
                        color: AppColors.fgFaint,
                        text: state.search.isEmpty && !state.hasFilters
                            ? l.soNoOrders
                            : l.soSearchNoResults(state.search),
                      ),
                    ],
                  ),
                  _ => ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: listPadding,
                    // The orders, then "No more orders".
                    itemCount: shown.length + 1,
                    separatorBuilder: (_, i) => SizedBox(height: i < shown.length - 1 ? _rowGap : 0),
                    itemBuilder: (context, i) {
                      if (i == shown.length) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: UISpace.paddingL),
                          child: Center(child: Caption(l.soNoMoreOrders, color: AppColors.fgFaint)),
                        );
                      }
                      final order = shown[i];
                      final (label, tone) = soStatusLabel(l, order.status);
                      return OrderListCardWidget(
                        groupedRadius: _radius(i, shown.length),
                        leadingIcon: Icons.receipt_long_outlined,
                        leadingColor: AppColors.primary,
                        title: order.number,
                        subtitle: order.outlet.name,
                        metaText: '${DateTimeHelper.toDate(date: order.date)} · ${paymentLabel(l, order.payment)}',
                        countLabel: l.soProductCount(order.lineCount),
                        amountText: money(order.net),
                        statusLabel: label,
                        statusColor: tone.strong,
                        statusIcon: soStatusIcon(order.status),
                        onTap: () => SecondaryOrdersView.openOrder(context, cubit, order),
                      );
                    },
                  ),
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The empty or failed state of the list: a round icon, the words, and an optional button.
class _Message extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  final Widget? action;

  const _Message({required this.icon, required this.color, required this.text, this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: UISpace.space10),
      child: Column(
        children: [
          Container(
            width: UISpace.space16,
            height: UISpace.space16,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.1)),
            child: Icon(icon, color: color, size: UISpace.iconM),
          ),
          const SizedBox(height: UISpace.space3),
          Label(text, color: AppColors.fgMuted, align: TextAlign.center),
          if (action case final button?) ...[const SizedBox(height: UISpace.space4), button],
        ],
      ),
    );
  }
}
