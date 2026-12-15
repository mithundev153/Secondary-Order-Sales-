import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/material.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/date_time_helper.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/sales_line_widgets.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/sales_order_widgets.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// A customer's dues, as a sheet: what they owe in all and how much is late, the dues by how late
/// (not due yet, 1–30, 31–60, 61–90, 90+ days), their last payment, and each unpaid invoice with
/// its due date. For the salesperson collecting money or deciding on more credit. Read from Odoo
/// (offline: what was last seen).
class CustomerDuesSheet extends StatefulWidget {
  final Customer customer;
  final Future<Either<Failure, CustomerDues>> Function() load;

  const CustomerDuesSheet({super.key, required this.customer, required this.load});

  static Future<void> show(
    BuildContext context, {
    required Customer customer,
    required Future<Either<Failure, CustomerDues>> Function() load,
  }) => showSalesSheet<void>(
    context,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.85,
      child: CustomerDuesSheet(customer: customer, load: load),
    ),
  );

  @override
  State<CustomerDuesSheet> createState() => _CustomerDuesSheetState();
}

class _CustomerDuesSheetState extends State<CustomerDuesSheet> {
  late Future<Either<Failure, CustomerDues>> _dues = widget.load();

  void _retry() => setState(() => _dues = widget.load());

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final today = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalesSheetHeader(title: l.duesTitle, subtitle: widget.customer.display),
        Expanded(
          child: FutureBuilder<Either<Failure, CustomerDues>>(
            future: _dues,
            builder: (context, snap) {
              final result = snap.data;
              if (result == null) return const SkeletonList();
              return result.fold(
                (failure) => SmartErrorState(message: ErrorText.ofFailure(l, failure), onRetry: _retry),
                (dues) {
                  final buckets = dues.buckets(today);
                  final overdue = dues.overdue(today);
                  final currency = dues.invoices.firstOrNull?.currency ?? 'BDT';
                  final bucketNames = [l.duesNotYet, l.duesDays30, l.duesDays60, l.duesDays90, l.duesDaysOver90];
                  final bucketTones = [
                    DashboardTone.success,
                    DashboardTone.warning,
                    DashboardTone.warning,
                    DashboardTone.danger,
                    DashboardTone.danger,
                  ];
                  return ListView(
                    padding: EdgeInsets.fromLTRB(
                      UISpace.paddingM,
                      UISpace.space2,
                      UISpace.paddingM,
                      MediaQuery.paddingOf(context).bottom + UISpace.space6,
                    ),
                    children: [
                      // --- Totals
                      DashboardSectionCard(
                        spacing: UISpace.space3,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _Figure(
                                  label: l.duesTotal,
                                  value: money(dues.totalDue, currency),
                                  color: dues.totalDue > 0 ? AppColors.fgDefault : AppColors.success700,
                                ),
                              ),
                              Expanded(
                                child: _Figure(
                                  label: l.duesOverdue,
                                  value: money(overdue, currency),
                                  color: overdue > 0 ? AppColors.danger : AppColors.success700,
                                ),
                              ),
                            ],
                          ),
                          if (dues.lastPaymentDate case final date?)
                            Caption(
                              l.duesLastPayment(
                                money(dues.lastPaymentAmount ?? 0, currency),
                                DateTimeHelper.toDate(date: date),
                              ),
                              color: AppColors.fgMuted,
                            )
                          else
                            Caption(l.duesNoPayment, color: AppColors.fgMuted),
                        ],
                      ),
                      if (dues.invoices.isEmpty) ...[
                        const SizedBox(height: UISpace.space6),
                        SmartEmptyState(icon: Icons.verified_outlined, title: l.duesNone, message: l.duesNoneHint),
                      ] else ...[
                        const SizedBox(height: UISpace.space4),

                        // --- By how late
                        DashboardSectionCard(
                          title: l.duesAging,
                          spacing: UISpace.space2,
                          children: [
                            for (final (i, amount) in buckets.indexed)
                              if (amount > 0)
                                Row(
                                  children: [
                                    DashboardTag.tone(text: bucketNames[i], tone: bucketTones[i], size: DashboardTagSize.small),
                                    const Spacer(),
                                    LabelBold(money(amount, currency)),
                                  ],
                                ),
                          ],
                        ),
                        const SizedBox(height: UISpace.space4),

                        // --- Invoices
                        DashboardSectionCard(
                          title: l.duesInvoices(dues.invoices.length),
                          spacing: UISpace.space2,
                          children: [
                            for (final inv in dues.invoices)
                              Builder(
                                builder: (context) {
                                  final late = inv.daysLate(today);
                                  return Container(
                                    padding: const EdgeInsets.all(UISpace.space3),
                                    decoration: BoxDecoration(
                                      color: late > 0 ? AppColors.danger50 : AppColors.bgMuted,
                                      borderRadius: UIRadius.lg,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              LabelBold(inv.number),
                                              Caption(
                                                [
                                                  if (inv.date case final d?) DateTimeHelper.toDate(date: d),
                                                  if (inv.dueDate case final d?) l.duesDueOn(DateTimeHelper.toDate(date: d)),
                                                ].join(' · '),
                                                color: AppColors.fgMuted,
                                              ),
                                              if (late > 0) CaptionBold(l.duesDaysLate(late), color: AppColors.danger),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: UISpace.space2),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            LabelBold(money(inv.due, inv.currency), color: late > 0 ? AppColors.danger : null),
                                            if (inv.due < inv.total)
                                              Caption(l.duesOf(money(inv.total, inv.currency)), color: AppColors.fgMuted),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ],
                    ],
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _Figure({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Caption(label, color: AppColors.fgMuted),
      const SizedBox(height: UISpace.space1),
      TitleSmall(value, color: color),
    ],
  );
}
