import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/material.dart';
import 'package:gbserp/core/di/service_locator.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/routes/app_routes.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/date_time_helper.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/domain/repositories/sales_order_repository.dart';
import 'package:gbserp/features/sales_order/presentation/widgets/sales_order_widgets.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// "Approvals": orders waiting for the signed-in user's approval (they are the order's approver,
/// zonal or divisional manager in Odoo), oldest first. A tap opens the order with Approve / Reject.
class ApprovalsPage extends StatefulWidget {
  const ApprovalsPage({super.key});

  @override
  State<ApprovalsPage> createState() => _ApprovalsPageState();
}

class _ApprovalsPageState extends State<ApprovalsPage> {
  final SalesOrderRepository _repository = sl<SalesOrderRepository>();
  late Future<Either<Failure, List<SalesOrder>>> _orders = _repository.getApprovals();

  /// Where this user approves, to say why the list is empty.
  late Future<Either<Failure, List<String>>> _levels = _repository.myApprovalLevels();

  Future<void> _reload() async {
    final next = _repository.getApprovals();
    setState(() {
      _orders = next;
      _levels = _repository.myApprovalLevels();
    });
    await next;
  }

  Future<void> _open(SalesOrder order) async {
    final changed = await Navigator.of(context).pushNamed(AppRoutes.salesOrderDetail, arguments: order.id);
    if (changed == true && mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: PrimaryAppBarWidget(title: l.approvalsTitle),
      body: FutureBuilder<Either<Failure, List<SalesOrder>>>(
        future: _orders,
        builder: (context, snap) {
          final result = snap.data;
          if (result == null) return const SkeletonList();
          return result.fold(
            (failure) => SmartErrorState(message: ErrorText.ofFailure(l, failure), onRetry: _reload),
            (orders) => RefreshIndicator(
              onRefresh: _reload,
              child: orders.isEmpty
                  ? LayoutBuilder(
                      builder: (context, box) => ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: box.maxHeight,
                            child: Center(
                              // Why it is empty: nothing waiting at the user's levels, or the user
                              // approves at no level in Odoo.
                              child: FutureBuilder<Either<Failure, List<String>>>(
                                future: _levels,
                                builder: (context, levelsSnap) {
                                  final levels = levelsSnap.data?.fold((_) => null, (v) => v);
                                  if (levels != null && levels.isEmpty) {
                                    return SmartEmptyState(
                                      icon: Icons.lock_outline_rounded,
                                      title: l.approvalsNotApprover,
                                      message: l.approvalsNotApproverHint,
                                    );
                                  }
                                  return SmartEmptyState(
                                    icon: Icons.task_alt_rounded,
                                    title: l.approvalsEmpty,
                                    message: levels == null
                                        ? l.approvalsEmptyHint
                                        : '${l.approvalsEmptyHint}\n\n${l.approvalsYourLevels}\n${levels.join('\n')}',
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        UISpace.paddingM,
                        UISpace.space4,
                        UISpace.paddingM,
                        MediaQuery.paddingOf(context).bottom + UISpace.space6,
                      ),
                      children: [
                        Caption(l.approvalsHint(orders.length), color: AppColors.fgMuted),
                        const SizedBox(height: UISpace.space3),
                        SmartCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              for (final (i, o) in orders.indexed)
                                Builder(
                                  builder: (context) {
                                    final (label, tone) = salesStatusLabel(l, o.status);
                                    return SmartListTile(
                                      icon: Icons.pending_actions_rounded,
                                      tone: tone,
                                      title: '${o.number} · ${o.customerName}',
                                      subtitle: [
                                        DateTimeHelper.toDate(date: o.date),
                                        money(o.total, o.currency),
                                      ].join(' · '),
                                      status: SmartStatusChip(label: label, tone: tone),
                                      divider: i > 0,
                                      onTap: () => _open(o),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }
}
