import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:primary_order/core/di/service_locator.dart';
import 'package:primary_order/core/error/error_text.dart';
import 'package:primary_order/core/presentation/smart/smart.dart';
import 'package:primary_order/core/routes/app_routes.dart';
import 'package:primary_order/core/theme/app_colors.dart';
import 'package:primary_order/core/utils/ui_spacing.dart';
import 'package:primary_order/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:primary_order/features/secondary_order/presentation/cubit/secondary_orders_cubit.dart';
import 'package:primary_order/features/secondary_order/presentation/widgets/so_widgets.dart';
import 'package:primary_order/l10n/app_localizations.dart';

/// My secondary orders as a page of its own (from the success page).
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
        appBar: SmartAppBar(title: l.soOrdersTitle, subtitle: l.soOrdersCount(state.orders.length)),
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

/// The orders list: a search field with a filter button beside it (the button opens a sheet to
/// pick Pending / Approved / Rejected / Received), the filter in force as a chip, then the orders.
/// A tap on an order opens its details.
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
      UISpace.space4,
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
  late final _search = TextEditingController(text: widget.cubit.state.search);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openFilter(SecondaryOrdersState state) async {
    final picked = await SoStatusFilterSheet.show(context, state: state);
    if (picked == null || !mounted) return;
    widget.cubit.filter(picked.status);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final cubit = widget.cubit;

    return BlocBuilder<SecondaryOrdersCubit, SecondaryOrdersState>(
      bloc: cubit,
      builder: (context, state) {
        final shown = state.shown;
        final status = state.status;

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: cubit.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: widget.padding,
            children: [
              ?widget.header,
              // Search, and the filter button beside it.
              Row(
                children: [
                  Expanded(
                    child: SmartTextField(
                      controller: _search,
                      hint: l.soOrdersSearchHint,
                      prefixIcon: Icons.search_rounded,
                      textInputAction: TextInputAction.search,
                      onChanged: cubit.searchFor,
                      onSubmitted: cubit.searchFor,
                    ),
                  ),
                  const SizedBox(width: UISpace.space2),
                  SmartIconButton(
                    icon: Icons.tune_rounded,
                    size: 48,
                    tone: status == null ? SmartTone.neutral : SmartTone.brand,
                    badge: status == null ? 0 : 1,
                    tooltip: l.soFilterTitle,
                    onPressed: () => _openFilter(state),
                  ),
                ],
              ),
              // The filter in force, removable.
              if (status != null) ...[
                const SizedBox(height: UISpace.space3),
                Align(
                  alignment: Alignment.centerLeft,
                  child: _FilterChip(
                    status: status,
                    onRemove: () => cubit.filter(null),
                  ),
                ),
              ],
              const SizedBox(height: UISpace.space4),
              Text(
                l.soOrdersFound(shown.length),
                style: text.bodySmall?.copyWith(color: AppColors.fgMuted, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: UISpace.space2),
              if (state.loading && state.orders.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: UISpace.space10),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (state.failure != null && state.orders.isEmpty)
                SmartErrorState(message: ErrorText.ofFailure(l, state.failure!), onRetry: cubit.load)
              else if (shown.isEmpty)
                SmartEmptyState(icon: Icons.receipt_long_outlined, title: l.soNoOrders, message: l.soNoOrdersBody)
              else
                for (final order in shown) ...[
                  SoOrderCard(order: order, onTap: () => SecondaryOrdersView.openOrder(context, cubit, order)),
                  const SizedBox(height: UISpace.space3),
                ],
            ],
          ),
        );
      },
    );
  }
}

/// "Status: Pending ✕"
class _FilterChip extends StatelessWidget {
  final SecondaryOrderStatus status;
  final VoidCallback onRemove;

  const _FilterChip({required this.status, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final (label, tone) = soStatusLabel(l, status);

    return SmartPressable(
      onTap: onRemove,
      child: Container(
        padding: const EdgeInsets.fromLTRB(UISpace.space3, UISpace.space1Half, UISpace.space2, UISpace.space1Half),
        decoration: BoxDecoration(
          gradient: Smart3D.surface(tone.soft, strength: 1.6),
          borderRadius: UIRadius.pill,
          border: Border.all(color: Smart3D.darken(tone.soft, 0.08)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(soStatusIcon(status), size: 16, color: tone.strong),
            const SizedBox(width: UISpace.space1Half),
            Text(
              l.soFilterActive(label),
              style: text.labelMedium?.copyWith(fontWeight: FontWeight.w700, color: tone.ink),
            ),
            const SizedBox(width: UISpace.space1),
            Icon(Icons.close_rounded, size: 16, color: tone.ink),
          ],
        ),
      ),
    );
  }
}

/// What the filter sheet returns: the status picked (null: all).
typedef SoFilterPick = ({SecondaryOrderStatus? status});

/// The status filter as a bottom sheet: All, Pending approval, Approved, Rejected, Received —
/// each with its count; the one in force is ticked. A tap picks it and closes the sheet.
class SoStatusFilterSheet extends StatelessWidget {
  final SecondaryOrdersState state;

  const SoStatusFilterSheet({super.key, required this.state});

  static Future<SoFilterPick?> show(BuildContext context, {required SecondaryOrdersState state}) =>
      showModalBottomSheet<SoFilterPick>(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        // Edge to edge, half the screen high.
        constraints: const BoxConstraints(maxWidth: double.infinity),
        builder: (_) => SoStatusFilterSheet(state: state),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;

    Widget option({required SecondaryOrderStatus? status, required String label, required int count, required SmartTone tone, required IconData icon}) {
      final selected = state.status == status;
      return SmartPressable(
        onTap: () => Navigator.of(context).pop<SoFilterPick>((status: status)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          margin: const EdgeInsets.only(bottom: UISpace.space2),
          padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space3),
          decoration: BoxDecoration(
            gradient: selected ? Smart3D.surface(tone.soft, strength: 1.8) : Smart3D.surface(AppColors.bgDefault),
            borderRadius: UIRadius.lg,
            border: Border.all(color: selected ? tone.strong : AppColors.borderDefault, width: selected ? 1.5 : 1),
            boxShadow: Smart3D.shadow(SmartDepth.low),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(gradient: Smart3D.surface(tone.soft, strength: 2), borderRadius: UIRadius.md),
                child: Icon(icon, size: 20, color: tone.strong),
              ),
              const SizedBox(width: UISpace.space3),
              Expanded(
                child: Text(
                  label,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.fgDefault),
                ),
              ),
              Text('$count', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: tone.ink)),
              const SizedBox(width: UISpace.space2),
              Icon(
                selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                color: selected ? tone.strong : AppColors.fgMuted,
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      height: MediaQuery.sizeOf(context).height * 0.5,
      padding: EdgeInsets.fromLTRB(
        UISpace.paddingM,
        UISpace.space3,
        UISpace.paddingM,
        UISpace.space3 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgDefault,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: Smart3D.shadow(SmartDepth.high),
      ),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: AppColors.borderStrong, borderRadius: UIRadius.pill),
            ),
          ),
          const SizedBox(height: UISpace.space4),
          Text(l.soFilterTitle, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault)),
          const SizedBox(height: UISpace.space1),
          Text(l.soFilterBody, style: text.bodySmall?.copyWith(color: AppColors.fgMuted)),
          const SizedBox(height: UISpace.space4),
          option(
            status: null,
            label: l.soAllOrders,
            count: state.orders.length,
            tone: SmartTone.brand,
            icon: Icons.all_inbox_rounded,
          ),
          for (final status in SecondaryOrderStatus.values)
            () {
              final (label, tone) = soStatusLabel(l, status);
              return option(status: status, label: label, count: state.count(status), tone: tone, icon: soStatusIcon(status));
            }(),
        ],
      ),
    );
  }
}

/// An order in a list: number, status, date, size and total. Tap: its details.
class SoOrderCard extends StatelessWidget {
  final SecondaryOrder order;
  final VoidCallback? onTap;

  const SoOrderCard({super.key, required this.order, this.onTap});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final (status, tone) = soStatusLabel(l, order.status);

    return SmartCard(
      accent: tone,
      onTap: onTap,
      padding: const EdgeInsets.all(UISpace.space3Half),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.number,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault),
                ),
              ),
              SmartStatusChip(label: status, tone: tone),
              if (onTap != null) ...[
                const SizedBox(width: UISpace.space1),
                const Icon(Icons.chevron_right_rounded, color: AppColors.fgMuted),
              ],
            ],
          ),
          const SizedBox(height: UISpace.space1),
          Row(
            children: [
              const Icon(Icons.storefront_outlined, size: 15, color: AppColors.fgMuted),
              const SizedBox(width: UISpace.space1),
              Expanded(
                child: Text(
                  order.outlet.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: AppColors.fgDefault),
                ),
              ),
            ],
          ),
          Text(
            '${DateFormat.yMMMd(l.localeName).add_jm().format(order.date)} · ${paymentLabel(l, order.payment)}',
            style: text.bodySmall?.copyWith(color: AppColors.fgMuted),
          ),
          const SizedBox(height: UISpace.space3),
          Row(
            children: [
              Expanded(
                child: Text(
                  l.soCartSummary(order.lineCount, qtyText(order.totalQty)),
                  style: text.bodySmall?.copyWith(color: AppColors.fgMuted),
                ),
              ),
              Text(
                money(order.net),
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
