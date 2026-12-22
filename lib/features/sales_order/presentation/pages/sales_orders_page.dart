import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/common/domain/entities/list_query_options.dart';
import 'package:gbserp/core/di/service_locator.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/offline/presentation/widgets/offline_status_banner.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/routes/app_routes.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/date_time_helper.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/presentation/cubit/sales_orders_cubit.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/sales_order_widgets.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// My sales orders as a page of its own (from the confirm page).
class SalesOrdersPage extends StatefulWidget {
  const SalesOrdersPage({super.key});

  @override
  State<SalesOrdersPage> createState() => _SalesOrdersPageState();
}

class _SalesOrdersPageState extends State<SalesOrdersPage> {
  late final SalesOrdersCubit _cubit = sl<SalesOrdersCubit>()..load();

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _newOrder() async {
    await Navigator.of(context).pushNamed(AppRoutes.salesOrderForm);
    if (mounted) await _cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return BlocBuilder<SalesOrdersCubit, SalesOrdersState>(
      bloc: _cubit,
      buildWhen: (previous, current) => previous.orders.length != current.orders.length,
      builder: (context, state) => Scaffold(
        backgroundColor: AppColors.bg,
        appBar: PrimaryAppBarWidget(title: l.salesOrdersTitle, subtitle: l.salesOrdersCount(state.total)),
        // Closes to its icon while the list scrolls down, opens again on the way back up.
        body: ScrollCollapsingFab(
          icon: Icons.add_shopping_cart_rounded,
          label: l.salesNewTitle,
          onPressed: _newOrder,
          child: SalesOrdersView(cubit: _cubit),
        ),
      ),
    );
  }
}

/// The order list, as the order history screen: the search pill with the filter button beside it
/// (the button opens the common filter sheet: status and date range), the search and filters in force as chips with "Clear all",
/// then the orders as one grouped card — number, customer, date, products, amount and status. Only the
/// list scrolls; the header, search and chips stay put. A tap opens the order.
///
/// Used by [SalesOrdersPage] and by the Orders tab of the main screen.
class SalesOrdersView extends StatefulWidget {
  final SalesOrdersCubit cubit;

  /// Above the search, e.g. the tab's own title.
  final Widget? header;
  final EdgeInsetsGeometry padding;

  /// Each card says whose order it is (a manager's lists).
  final bool showSalesperson;

  const SalesOrdersView({
    super.key,
    required this.cubit,
    this.header,
    this.showSalesperson = false,
    this.padding = const EdgeInsets.fromLTRB(
      UISpace.paddingM,
      UISpace.space3,
      UISpace.paddingM,
      ScrollCollapsingFab.clearance,
    ),
  });

  static Future<void> openOrder(BuildContext context, SalesOrdersCubit cubit, SalesOrder order) async {
    // Not on the server yet: the Sync page shows it, with retry / discard.
    if (order.savedOnPhone) {
      await Navigator.of(context).pushNamed(AppRoutes.syncCenter);
      return;
    }
    final changed = await Navigator.of(context).pushNamed(AppRoutes.salesOrderDetail, arguments: order.id);
    if (changed == true) await cubit.load();
  }

  @override
  State<SalesOrdersView> createState() => _SalesOrdersViewState();
}

class _SalesOrdersViewState extends State<SalesOrdersView> {
  /// The gap between the order cards.
  static const double _rowGap = UISpace.space2Half;

  late final _search = TextEditingController(text: widget.cubit.state.search);
  final _focus = FocusNode();

  /// The last searches of this session, newest first, offered while the field is focused and empty.
  static final List<String> _recent = [];

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
    _search.addListener(_onText);
  }

  /// Leaving the field with a search in it keeps it among the recent ones.
  void _onFocus() {
    if (!_focus.hasFocus) _remember(_search.text);
    setState(() {});
  }

  void _onText() {
    if (_focus.hasFocus) setState(() {});
  }

  void _remember(String text) {
    final q = text.trim();
    if (q.length < 2) return;
    _recent
      ..removeWhere((r) => r.toLowerCase() == q.toLowerCase())
      ..insert(0, q);
    if (_recent.length > 5) _recent.removeLast();
  }

  void _useRecent(String q) {
    _search.text = q;
    _search.selection = TextSelection.collapsed(offset: q.length);
    _focus.unfocus();
    widget.cubit.searchFor(q);
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocus)
      ..dispose();
    _search
      ..removeListener(_onText)
      ..dispose();
    super.dispose();
  }

  /// The filters the common sheet offers: status (a dropdown) and a date range.
  List<FilterFieldOption> _filterOptions(AppLocalizations l) => [
    FilterFieldOption(
      key: SalesOrdersState.statusKey,
      label: l.salesStatus,
      type: FilterFieldType.dropdown,
      values: [
        for (final status in SalesOrderStatus.values)
          FilterValueOption(label: salesStatusLabel(l, status).$1, value: status.name),
      ],
    ),
    FilterFieldOption(key: SalesOrdersState.fromKey, label: l.salesFromDate, type: FilterFieldType.date),
    FilterFieldOption(key: SalesOrdersState.toKey, label: l.salesToDate, type: FilterFieldType.date),
  ];

  Future<void> _openFilter(SalesOrdersState state) async {
    FocusScope.of(context).unfocus();
    final l = AppLocalizations.of(context)!;
    final picked = await ListFilterSheet.show(
      context,
      options: _filterOptions(l),
      current: state.filterValues,
      // Each status chip in its own colour and icon, as on the order cards.
      valueStyle: (key, value) {
        if (key != SalesOrdersState.statusKey) return null;
        final status = SalesOrderStatus.values.where((s) => s.name == value).firstOrNull;
        if (status == null) return null;
        return FilterValueStyle(icon: salesStatusIcon(status), color: salesStatusLabel(l, status).$2.strong);
      },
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

  /// The search and filters in force as chips, or null while nothing is applied.
  Widget? _activeBar(AppLocalizations l, SalesOrdersState state) {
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

    return BlocBuilder<SalesOrdersCubit, SalesOrdersState>(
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
                  // Offline, or orders waiting / refused on the phone: one line, tap for the Sync page.
                  const OfflineStatusBanner(padding: EdgeInsets.only(bottom: UISpace.space3)),
                  SearchFieldWidget<String>(
                    controller: _search,
                    focusNode: _focus,
                    hintText: l.salesOrdersSearchHint,
                    padding: EdgeInsets.zero,
                    onChanged: cubit.searchFor,
                    onSubmitted: (q) {
                      _remember(q);
                      cubit.searchFor(q);
                    },
                    onClear: _clearSearch,
                    // While the search runs on the server.
                    busy: state.loading && state.search.isNotEmpty,
                    trailing: SearchFilterButton(active: state.hasFilters, onTap: () => _openFilter(state)),
                    // Focused and empty: the recent searches, one tap to run again.
                    showSuggestions: _focus.hasFocus && _search.text.isEmpty && _recent.isNotEmpty,
                    suggestions: [
                      for (final q in _recent) SearchSuggestion(value: q, label: q, icon: Icons.history_rounded),
                    ],
                    onSuggestionSelected: _useRecent,
                  ),
                  ?bar,
                  const SizedBox(height: UISpace.space3),
                  if (shown.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: UISpace.space2),
                      child: Caption(
                        state.search.isEmpty
                            ? l.salesOrdersFound(state.total)
                            : l.salesSearchResults(state.total, state.search),
                        color: AppColors.fgMuted,
                      ),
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
                            ? l.salesNoOrders
                            : l.salesSearchNoResults(state.search),
                      ),
                    ],
                  ),
                  _ => ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: listPadding,
                    // The orders, then the next page loading (asked for as the end comes into
                    // view), its retry, or "No more orders".
                    itemCount: shown.length + 1,
                    separatorBuilder: (_, i) => SizedBox(height: i < shown.length - 1 ? _rowGap : 0),
                    itemBuilder: (context, i) {
                      if (i == shown.length) {
                        if (state.loadMoreFailure != null) {
                          return Center(
                            child: SmartButton.ghost(
                              label: l.loadMoreFailed,
                              icon: Icons.refresh_rounded,
                              onPressed: cubit.loadMore,
                            ),
                          );
                        }
                        if (state.hasMore) {
                          if (!state.loadingMore) WidgetsBinding.instance.addPostFrameCallback((_) => cubit.loadMore());
                          return const Padding(
                            padding: EdgeInsets.all(UISpace.space4),
                            child: Center(
                              child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5)),
                            ),
                          );
                        }
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: UISpace.paddingL),
                          child: Center(child: Caption(l.salesNoMoreOrders, color: AppColors.fgFaint)),
                        );
                      }
                      final order = shown[i];
                      return SalesOrderCard(
                        order: order,
                        showSalesperson: widget.showSalesperson,
                        onTap: () => SalesOrdersView.openOrder(context, cubit, order),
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

/// An order as its own light card: a strip of the status colour down the left; the number with
/// the status pill; the customer with the code; then the date and products, and the amount. Used
/// by the Orders list and the dashboard's recent orders.
class SalesOrderCard extends StatelessWidget {
  final SalesOrder order;
  final VoidCallback onTap;

  /// Whose order it is, under the customer (a manager's lists).
  final bool showSalesperson;

  const SalesOrderCard({super.key, required this.order, required this.onTap, this.showSalesperson = false});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final (statusLabel, tone) = order.savedOnPhone
        ? (l.salesSavedOnPhoneShort, SmartTone.neutral)
        : salesStatusLabel(l, order.status);
    final statusIcon = order.savedOnPhone ? Icons.cloud_upload_outlined : salesStatusIcon(order.status);
    final products = l.salesProductCount(order.lineCount);
    final text = Theme.of(context).textTheme;
    final customer = order.customerCode.isEmpty ? order.customerName : '${order.customerName} · ${order.customerCode}';
    final salesperson = showSalesperson ? order.salespersonName : '';
    return SoftCard(
      onTap: onTap,
      accent: tone.strong,
      radius: const BorderRadius.all(Radius.circular(18)),
      padding: const EdgeInsets.fromLTRB(UISpace.space4 + 2, UISpace.space3, UISpace.space3, UISpace.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.number,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: UISpace.space2),
              Container(
                padding: const EdgeInsets.fromLTRB(UISpace.space1Half, 3, UISpace.space2, 3),
                decoration: BoxDecoration(color: tone.soft, borderRadius: UIRadius.pill),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 13, color: tone.ink),
                    const SizedBox(width: 3),
                    Text(statusLabel, style: text.labelSmall?.copyWith(color: tone.ink, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            customer,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(color: AppColors.fgSoft),
          ),
          if (salesperson.isNotEmpty) ...[
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.person_outline_rounded, size: 13, color: AppColors.fgFaint),
                const SizedBox(width: 4),
                Expanded(child: Caption(salesperson, color: AppColors.fgMuted, maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            ),
          ],
          const SizedBox(height: UISpace.space2Half),
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded, size: 13, color: AppColors.fgFaint),
              const SizedBox(width: 4),
              Caption(DateTimeHelper.toDate(date: order.date), color: AppColors.fgMuted),
              const SizedBox(width: UISpace.space3),
              const Icon(Icons.inventory_2_outlined, size: 13, color: AppColors.fgFaint),
              const SizedBox(width: 4),
              Flexible(child: Caption(products, color: AppColors.fgMuted, maxLines: 1, overflow: TextOverflow.ellipsis)),
              const Spacer(),
              Text(
                money(order.total, order.currency),
                style: text.titleSmall?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
