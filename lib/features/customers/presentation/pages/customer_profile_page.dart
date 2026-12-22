import 'package:flutter/material.dart';
import 'package:gbserp/core/common/auth/user_scope.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/di/service_locator.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/routes/app_routes.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/date_time_helper.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/customers/presentation/cubit/customers_cubits.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/customer_dues_sheet.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/sales_order_widgets.dart';
import 'package:gbserp/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// One customer on a page: who they are and how to reach them (Call), their balance and credit
/// limit as Odoo works them out now, their dues, their addresses, and their latest orders — with
/// "New order" for them in one tap.
class CustomerProfilePage extends StatefulWidget {
  final CustomerActivity activity;

  const CustomerProfilePage({super.key, required this.activity});

  @override
  State<CustomerProfilePage> createState() => _CustomerProfilePageState();
}

class _CustomerProfilePageState extends State<CustomerProfilePage> {
  late final CustomerProfileCubit _cubit = sl<CustomerProfileCubit>(param1: widget.activity.customer)..load();

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _call(String phone) async {
    final number = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final ok = await launchUrl(Uri(scheme: 'tel', path: number));
    if (!ok && mounted) SmartToast.error(context, AppLocalizations.of(context)!.customerCallFailed);
  }

  Future<void> _newOrder(Customer customer) async {
    await Navigator.of(context).pushNamed(AppRoutes.salesOrderForm, arguments: customer);
    if (mounted) await _cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final today = DateTime.now();
    final days = widget.activity.daysSince(today);

    return BlocBuilder<CustomerProfileCubit, CustomerProfileState>(
      bloc: _cubit,
      builder: (context, state) {
        final c = state.customer;
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: PrimaryAppBarWidget(title: c.name),
          body: RefreshIndicator(
            onRefresh: _cubit.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                UISpace.paddingM,
                UISpace.space4,
                UISpace.paddingM,
                MediaQuery.paddingOf(context).bottom + UISpace.space8,
              ),
              children: [
                // --- Who
                DashboardSectionCard(
                  spacing: UISpace.space3,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: SmartTone.brand.soft, borderRadius: UIRadius.md),
                          child: Icon(Icons.storefront_outlined, color: SmartTone.brand.ink),
                        ),
                        const SizedBox(width: UISpace.space3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TitleSmall(c.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                              Caption(
                                [c.code, c.customerType].where((s) => s.isNotEmpty).join(' · '),
                                color: AppColors.fgMuted,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (c.contactPerson.isNotEmpty || c.phone.isNotEmpty)
                      Caption([c.contactPerson, c.phone].where((s) => s.isNotEmpty).join(' · '), color: AppColors.fgMuted),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: DashboardTag.tone(
                      text: days == null
                          ? l.customersNeverOrdered
                          : days == 0
                          ? l.customersOrderedToday
                          : l.customersLastOrder(days),
                      tone: days == null || days >= 60
                          ? DashboardTone.danger
                          : days >= 30
                          ? DashboardTone.warning
                          : DashboardTone.success,
                    ),
                    ),
                    Row(
                      children: [
                        if (c.phone.isNotEmpty) ...[
                          Expanded(
                            child: SmartButton.outline(
                              label: l.customerCall,
                              icon: Icons.call_outlined,
                              onPressed: () => _call(c.phone),
                            ),
                          ),
                          const SizedBox(width: UISpace.space2),
                        ],
                        // A zonal / divisional manager doesn't take orders.
                        if (!sl<UserScope>().value.isArea)
                          Expanded(
                            child: SmartButton.primary(
                              label: l.salesNewTitle,
                              icon: Icons.add_shopping_cart_rounded,
                              onPressed: () => _newOrder(c),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: UISpace.space4),

                // --- Money
                DashboardSectionCard(
                  title: l.customerMoney,
                  spacing: UISpace.space3,
                  children: [
                    CustomerCreditFigures(customer: c, loading: state.loadingCredit),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SmartButton.ghost(
                        label: l.duesSee,
                        icon: Icons.receipt_long_outlined,
                        size: SmartButtonSize.sm,
                        onPressed: () =>
                            CustomerDuesSheet.show(context, customer: c, load: () => _cubit.repository.getDues(c)),
                      ),
                    ),
                  ],
                ),

                // --- Addresses
                if (c.addresses.isNotEmpty) ...[
                  const SizedBox(height: UISpace.space4),
                  DashboardSectionCard(
                    title: l.customerAddresses,
                    spacing: UISpace.space2,
                    children: [
                      for (final a in c.addresses)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.location_on_outlined, size: 18, color: AppColors.fgMuted),
                            const SizedBox(width: UISpace.space2),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  LabelBold(a.label),
                                  Caption(a.address, color: AppColors.fgMuted),
                                ],
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: UISpace.space4),

                // --- Latest orders
                DashboardSectionCard(
                  title: l.customerRecentOrders,
                  spacing: UISpace.space2,
                  children: [
                    if (state.loadingOrders && state.orders.isEmpty)
                      const LinearProgressIndicator(minHeight: 2)
                    else if (state.ordersFailure case final failure? when state.orders.isEmpty)
                      Caption(ErrorText.ofFailure(l, failure), color: AppColors.danger)
                    else if (state.orders.isEmpty)
                      Caption(l.customersNeverOrdered, color: AppColors.fgMuted)
                    else
                      for (final (i, o) in state.orders.indexed)
                        Builder(
                          builder: (context) {
                            final (label, tone) = salesStatusLabel(l, o.status);
                            return SmartListTile(
                              icon: salesStatusIcon(o.status),
                              tone: tone,
                              title: o.number,
                              subtitle: [
                                DateTimeHelper.toDate(date: o.date),
                                money(o.total, o.currency),
                              ].join(' · '),
                              status: SmartStatusChip(label: label, tone: tone),
                              divider: i > 0,
                              onTap: () => Navigator.of(context).pushNamed(AppRoutes.salesOrderDetail, arguments: o.id),
                            );
                          },
                        ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
