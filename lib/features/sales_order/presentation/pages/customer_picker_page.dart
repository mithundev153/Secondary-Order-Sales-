import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/di/service_locator.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/routes/app_routes.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/presentation/cubit/customers_cubit.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/sales_order_widgets.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// New sales order, first: who it is for. The search pill (name or code), then the customers as one
/// grouped card — name, code and type, balance against credit limit, "Over limit" in red. A tap
/// opens the order form for them.
class CustomerPickerPage extends StatefulWidget {
  const CustomerPickerPage({super.key});

  @override
  State<CustomerPickerPage> createState() => _CustomerPickerPageState();
}

class _CustomerPickerPageState extends State<CustomerPickerPage> {
  late final CustomersCubit _cubit = sl<CustomersCubit>()..load();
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
    _debounce = Timer(const Duration(milliseconds: 300), () => _cubit.searchFor(text));
  }

  void _clearSearch() {
    _debounce?.cancel();
    _search.clear();
    FocusScope.of(context).unfocus();
    _cubit.searchFor('');
  }

  /// The form replaces this page, so back from the form returns to where the order began.
  void _pick(Customer customer) =>
      Navigator.of(context).pushReplacementNamed(AppRoutes.salesOrderForm, arguments: customer);

  BorderRadius _radius(int index, int count) {
    const corner = Radius.circular(UIRadius.radiusLg);
    if (count == 1) return UIRadius.lg;
    if (index == 0) return const BorderRadius.vertical(top: corner);
    if (index == count - 1) return const BorderRadius.vertical(bottom: corner);
    return BorderRadius.zero;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: PrimaryAppBarWidget(title: l.salesNewTitle, subtitle: l.salesPickCustomer),
      body: Column(
        children: [
          SearchFieldWidget<void>(
            controller: _search,
            hintText: l.salesCustomerSearchHint,
            onChanged: _onSearch,
            onSubmitted: _cubit.searchFor,
            onClear: _clearSearch,
          ),
          Expanded(
            child: BlocBuilder<CustomersCubit, CustomersState>(
              bloc: _cubit,
              builder: (context, state) {
                if (state.loading && state.customers.isEmpty) return const SkeletonList();
                if (state.failure != null && state.customers.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BodySmall(ErrorText.ofFailure(l, state.failure!), color: AppColors.fgMuted, align: TextAlign.center),
                        const SizedBox(height: UISpace.space2),
                        GhostButtonWidget(text: l.retry, size: ButtonSize.sm, onPressed: _cubit.load),
                      ],
                    ),
                  );
                }
                if (state.customers.isEmpty) {
                  return Center(child: BodySmall(l.salesNoCustomers, color: AppColors.fgMuted));
                }
                final customers = state.customers;
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _cubit.load,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(
                      UISpace.paddingM,
                      UISpace.space2,
                      UISpace.paddingM,
                      MediaQuery.paddingOf(context).bottom + UISpace.space8,
                    ),
                    itemCount: customers.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 2),
                    itemBuilder: (context, index) {
                      final customer = customers[index];
                      return OrderListCardWidget(
                        groupedRadius: _radius(index, customers.length),
                        leadingIcon: Icons.business_rounded,
                        leadingColor: AppColors.primary,
                        title: customer.name,
                        subtitle: '${customer.code} · ${customer.customerType}',
                        metaText: l.salesLimitMeta(money(customer.creditLimit)),
                        amountText: money(customer.balance),
                        statusLabel: customer.overCreditLimit ? l.salesOverLimitShort : null,
                        statusColor: customer.overCreditLimit ? AppColors.danger : null,
                        onTap: () => _pick(customer),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
