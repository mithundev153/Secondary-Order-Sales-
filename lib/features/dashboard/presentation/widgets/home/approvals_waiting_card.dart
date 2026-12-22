import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/routes/app_routes.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/date_time_helper.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/dashboard/presentation/cubit/dashboard_approvals_cubit.dart';
import 'package:gbserp/features/dashboard/presentation/widgets/home/sales_dashboard_widgets.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// For an approver (zonal or divisional manager, a channel level): what waits for them. The count
/// and how long the oldest has waited, the oldest three (number, customer, salesperson, amount;
/// a tap opens the order to approve or reject), and See all for the Approvals list. "All clear"
/// when nothing waits.
class ApprovalsWaitingCard extends StatefulWidget {
  const ApprovalsWaitingCard({super.key});

  /// How many waiting orders the card lists.
  static const int shown = 3;

  @override
  State<ApprovalsWaitingCard> createState() => _ApprovalsWaitingCardState();
}

class _ApprovalsWaitingCardState extends State<ApprovalsWaitingCard> {
  @override
  void initState() {
    super.initState();
    // Shown only to an approver: load the first time, whatever loaded the profile first.
    final cubit = context.read<DashboardApprovalsCubit>();
    if (!cubit.state.loaded && !cubit.state.loading) cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final cubit = context.read<DashboardApprovalsCubit>();

    return BlocBuilder<DashboardApprovalsCubit, DashboardApprovalsState>(
      builder: (context, state) {
        if (!state.loaded && !state.loading && state.failure == null) return const SizedBox.shrink();
        final orders = state.orders;
        final oldest = orders.isEmpty ? null : orders.map((o) => o.date).reduce((a, b) => a.isBefore(b) ? a : b);
        final days = oldest == null ? 0 : DateTime.now().difference(oldest).inDays;
        final tone = orders.isEmpty ? SmartTone.success : SmartTone.warning;

        Future<void> open(String route, {Object? arguments}) async {
          await Navigator.of(context).pushNamed(route, arguments: arguments);
          // An order may have been approved or rejected there.
          await cubit.load();
        }

        return SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: tone.soft, borderRadius: BorderRadius.circular(12)),
                    child: Icon(
                      orders.isEmpty ? Icons.task_alt_rounded : Icons.fact_check_outlined,
                      color: tone.strong,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: UISpace.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.dashApprovalsTitle,
                          style: text.titleSmall?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 1),
                        Caption(
                          state.loading && !state.loaded
                              ? l.dashApprovalsLoading
                              : orders.isEmpty
                              ? l.dashApprovalsClear
                              : l.dashApprovalsOldest(days),
                          color: AppColors.fgMuted,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (state.loading)
                    const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  else if (orders.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: UISpace.space2Half, vertical: UISpace.space1),
                      decoration: BoxDecoration(color: AppColors.warning, borderRadius: UIRadius.pill),
                      child: Text(
                        '${orders.length}',
                        style: text.labelLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                      ),
                    ),
                ],
              ),
              if (orders.isNotEmpty) ...[
                const SizedBox(height: UISpace.space3),
                for (final (i, order) in orders.take(ApprovalsWaitingCard.shown).indexed) ...[
                  if (i > 0) const Divider(height: UISpace.space3, thickness: 1, color: AppColors.borderDefault),
                  _WaitingRow(order: order, onTap: () => open(AppRoutes.salesOrderDetail, arguments: order.id)),
                ],
                const SizedBox(height: UISpace.space3),
                Material(
                  color: AppColors.warning50,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => open(AppRoutes.approvals),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: UISpace.space2Half),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          LabelBold(l.dashApprovalsSeeAll(orders.length), color: AppColors.warning700),
                          const SizedBox(width: UISpace.space1),
                          const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.warning700),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// A waiting order: number and amount, customer, then salesperson and how long it has waited.
class _WaitingRow extends StatelessWidget {
  final SalesOrder order;
  final VoidCallback onTap;

  const _WaitingRow({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final days = DateTime.now().difference(order.date).inDays;
    final meta = [
      if (order.salespersonName.isNotEmpty) order.salespersonName,
      days == 0 ? l.dashApprovalsToday : l.dashApprovalsDaysAgo(days),
    ].join(' · ');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: UISpace.space1),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.number,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelLarge?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w700),
                  ),
                  Caption(
                    order.customerCode.isEmpty ? order.customerName : '${order.customerName} · ${order.customerCode}',
                    color: AppColors.fgSoft,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  CaptionSmall(
                    meta,
                    color: days >= 2 ? AppColors.warning700 : AppColors.fgMuted,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
            const SizedBox(width: UISpace.space2),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                LabelBold(compactMoney(order.total), color: AppColors.primary),
                CaptionSmall(DateTimeHelper.toDate(date: order.date, format: 'dd MMM'), color: AppColors.fgMuted),
              ],
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.fgFaint),
          ],
        ),
      ),
    );
  }
}
