import 'package:flutter/material.dart';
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
/// 60 days, or never — who to call or visit. Each row says when they last ordered; a tap opens the
/// customer.
class MyCustomersPage extends StatefulWidget {
  /// Opens on this filter (e.g. "No order 30+ days" from the dashboard).
  final CustomerFilter filter;

  const MyCustomersPage({super.key, this.filter = CustomerFilter.all});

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

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: PrimaryAppBarWidget(title: l.customersTitle),
      body: BlocBuilder<CustomersCubit, CustomersState>(
        bloc: _cubit,
        builder: (context, state) {
          final shown = state.shown;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space3, UISpace.paddingM, 0),
                child: SmartTextField(
                  hint: l.customersSearchHint,
                  prefixIcon: Icons.search_rounded,
                  onChanged: _cubit.search,
                  textInputAction: TextInputAction.search,
                ),
              ),
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: UISpace.paddingM, vertical: UISpace.space2),
                  children: [
                    for (final f in CustomerFilter.values)
                      Padding(
                        padding: const EdgeInsets.only(right: UISpace.space2),
                        child: ChoiceChip(
                          label: Text(state.loading ? _filterLabel(l, f) : '${_filterLabel(l, f)} (${state.count(f)})'),
                          selected: state.filter == f,
                          onSelected: (_) => _cubit.filter(f),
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
                            padding: EdgeInsets.fromLTRB(
                              UISpace.paddingM,
                              UISpace.space1,
                              UISpace.paddingM,
                              MediaQuery.paddingOf(context).bottom + UISpace.space6,
                            ),
                            itemCount: shown.length,
                            itemBuilder: (context, i) {
                              final a = shown[i];
                              final (text, tone) = _lastOrder(l, a, today);
                              return Padding(
                                padding: const EdgeInsets.only(bottom: UISpace.space2),
                                child: SmartCard(
                                  padding: EdgeInsets.zero,
                                  child: SmartListTile(
                                    icon: Icons.storefront_outlined,
                                    tone: tone,
                                    title: a.customer.display,
                                    subtitle: text,
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(builder: (_) => CustomerProfilePage(activity: a)),
                                    ),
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
      ),
    );
  }
}
