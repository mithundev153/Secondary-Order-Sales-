import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/di/service_locator.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/customers/presentation/cubit/customers_cubits.dart';
import 'package:gbserp/features/customers/presentation/pages/customer_profile_page.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// "My customers": search by name, code or phone; filter to the ones who haven't ordered for 30 or
/// 60 days, or never — who to call or visit. Each row shows the initials in a colour by how long
/// since they ordered, the code, the last order and the order count; a tap opens the customer.
///
/// As a page (from the side menu) it has its app bar; as the main screen's Customers tab
/// ([embedded]) it has the tab's large title instead, like Orders.
class MyCustomersPage extends StatefulWidget {
  /// Opens on this filter (e.g. "No order 30+ days" from the dashboard).
  final CustomerFilter filter;

  /// Shown as a tab of the main screen: no app bar, the tab's title header.
  final bool embedded;

  /// The page's title; "My customers" when null (a manager's app says "Team customers").
  final String? title;

  const MyCustomersPage({super.key, this.filter = CustomerFilter.all, this.embedded = false, this.title});

  @override
  State<MyCustomersPage> createState() => _MyCustomersPageState();
}

class _MyCustomersPageState extends State<MyCustomersPage> {
  late final CustomersCubit _cubit = sl<CustomersCubit>()
    ..filter(widget.filter)
    ..load();

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  static String _filterLabel(AppLocalizations l, CustomerFilter f) => switch (f) {
    CustomerFilter.all => l.customersAll,
    CustomerFilter.quiet30 => l.customersQuiet30,
    CustomerFilter.quiet60 => l.customersQuiet60,
    CustomerFilter.never => l.customersNever,
  };

  /// "Last order 12 days ago · 8 orders", in a tone by how long ago.
  static (String, SmartTone) _lastOrder(AppLocalizations l, CustomerActivity a, DateTime today) {
    final days = a.daysSince(today);
    if (days == null) return (l.customersNeverOrdered, SmartTone.danger);
    final when = days == 0 ? l.customersOrderedToday : l.customersLastOrder(days);
    final text = '$when · ${l.customersOrderCount(a.orderCount)}';
    return (text, days >= 60 ? SmartTone.danger : days >= 30 ? SmartTone.warning : SmartTone.success);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final today = DateTime.now();
    final embedded = widget.embedded;

    final body = BlocBuilder<CustomersCubit, CustomersState>(
      bloc: _cubit,
      builder: (context, state) {
        final shown = state.shown;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                UISpace.paddingM,
                embedded ? MediaQuery.paddingOf(context).top + UISpace.space3 : UISpace.space3,
                UISpace.paddingM,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (embedded)
                    TabPageHeader(
                      title: (widget.title ?? l.customersTitle),
                      subtitle: state.loading && state.all.isEmpty ? null : l.customersTotal(state.all.length),
                    ),
                  SmartTextField(
                    hint: l.customersSearchHint,
                    prefixIcon: Icons.search_rounded,
                    onChanged: _cubit.search,
                    textInputAction: TextInputAction.search,
                  ),
                ],
              ),
            ),
            // The filters as pills: the current one in the brand blue, each with its count.
            SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: UISpace.paddingM, vertical: UISpace.space2Half),
                children: [
                  for (final f in CustomerFilter.values)
                    Padding(
                      padding: const EdgeInsets.only(right: UISpace.space2),
                      child: _FilterPill(
                        label: _filterLabel(l, f),
                        count: state.loading ? null : state.count(f),
                        selected: state.filter == f,
                        tone: switch (f) {
                          CustomerFilter.all => SmartTone.brand,
                          CustomerFilter.quiet30 => SmartTone.warning,
                          CustomerFilter.quiet60 || CustomerFilter.never => SmartTone.danger,
                        },
                        onTap: () {
                          HapticFeedback.selectionClick();
                          _cubit.filter(f);
                        },
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: () {
                if (state.loading && state.all.isEmpty) return const SkeletonList();
                if (state.failure case final failure? when state.all.isEmpty) {
                  return SmartErrorState(message: ErrorText.ofFailure(l, failure), onRetry: _cubit.load);
                }
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _cubit.load,
                  child: shown.isEmpty
                      ? LayoutBuilder(
                          builder: (context, box) => ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(
                                height: box.maxHeight,
                                child: Center(
                                  child: SmartEmptyState(
                                    icon: Icons.groups_outlined,
                                    title: state.filter == CustomerFilter.all ? l.customersEmpty : l.customersAllActive,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: EdgeInsets.fromLTRB(
                            UISpace.paddingM,
                            UISpace.space1,
                            UISpace.paddingM,
                            (embedded ? 0 : MediaQuery.paddingOf(context).bottom) + UISpace.space6,
                          ),
                          itemCount: shown.length,
                          itemBuilder: (context, i) {
                            final a = shown[i];
                            final (text, tone) = _lastOrder(l, a, today);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: UISpace.space2Half),
                              child: _CustomerTile(
                                activity: a,
                                lastOrder: text,
                                tone: tone,
                                orders: l.customersOrderCount(a.orderCount),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(builder: (_) => CustomerProfilePage(activity: a)),
                                ),
                              ),
                            );
                          },
                        ),
                );
              }(),
            ),
          ],
        );
      },
    );

    if (embedded) return body;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: PrimaryAppBarWidget(title: (widget.title ?? l.customersTitle)),
      body: body,
    );
  }
}

/// A filter as a pill: white with a hairline while off; in the brand blue with white text while
/// on. The count sits in a small bubble in the filter's tone.
class _FilterPill extends StatelessWidget {
  final String label;
  final int? count;
  final bool selected;
  final SmartTone tone;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.count,
    required this.selected,
    required this.tone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final quick = DashboardMotion.of(context, DashboardMotion.quick);
    final text = Theme.of(context).textTheme.labelMedium;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: quick,
        curve: DashboardMotion.standard,
        padding: const EdgeInsets.fromLTRB(UISpace.space3Half, 0, UISpace.space2, 0),
        decoration: BoxDecoration(
          color: selected ? AppColors.brand600 : AppColors.bgDefault,
          borderRadius: UIRadius.pill,
          border: Border.all(color: selected ? AppColors.brand600 : AppColors.borderDefault),
          boxShadow: selected
              ? const [BoxShadow(color: Color(0x33004A9C), blurRadius: 10, offset: Offset(0, 4))]
              : SoftCard.shadow,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: text?.copyWith(
                color: selected ? Colors.white : AppColors.fgSoft,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (count case final c?) ...[
              const SizedBox(width: UISpace.space1Half),
              AnimatedContainer(
                duration: quick,
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: selected ? Colors.white.withValues(alpha: 0.2) : tone.soft,
                  borderRadius: UIRadius.pill,
                ),
                child: Text(
                  '$c',
                  style: text?.copyWith(
                    fontSize: 11,
                    color: selected ? Colors.white : tone.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ] else
              const SizedBox(width: UISpace.space1Half),
          ],
        ),
      ),
    );
  }
}

/// A customer: initials in a ring of the activity's colour, the name with the code under it, the
/// last order with a coloured dot, and the order count on the right.
class _CustomerTile extends StatelessWidget {
  final CustomerActivity activity;
  final String lastOrder;
  final SmartTone tone;
  final String orders;
  final VoidCallback onTap;

  const _CustomerTile({
    required this.activity,
    required this.lastOrder,
    required this.tone,
    required this.orders,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = activity.customer;
    final text = Theme.of(context).textTheme;
    final initials = c.name
        .replaceAll(RegExp(r'[^A-Za-z0-9\u0980-\u09FF ]'), ' ')
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(UISpace.space3, UISpace.space3, UISpace.space2, UISpace.space3),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tone.soft,
              shape: BoxShape.circle,
              border: Border.all(color: tone.strong.withValues(alpha: 0.35), width: 2),
            ),
            child: Text(
              initials.isEmpty ? '?' : initials,
              style: text.titleSmall?.copyWith(color: tone.ink, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: UISpace.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w700),
                ),
                if (c.code.isNotEmpty) ...[
                  const SizedBox(height: 1),
                  Caption(c.code, color: AppColors.fgMuted, maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
                const SizedBox(height: UISpace.space1),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(color: tone.strong, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: UISpace.space1Half),
                    Expanded(
                      child: Caption(lastOrder.split(' · ').first, color: tone.ink, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: UISpace.space2),
          if (activity.orderCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: UISpace.space2, vertical: 3),
              decoration: BoxDecoration(color: AppColors.bgMuted, borderRadius: UIRadius.pill),
              child: Text(
                orders,
                style: text.labelSmall?.copyWith(color: AppColors.fgSoft, fontWeight: FontWeight.w700),
              ),
            ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.fgFaint),
        ],
      ),
    );
  }
}
