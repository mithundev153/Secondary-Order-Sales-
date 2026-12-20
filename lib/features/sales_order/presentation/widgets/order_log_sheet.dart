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
import 'package:gbserp/l10n/app_localizations.dart';

/// An order's log, as the web's chatter: who wrote or changed what and when — messages, internal
/// notes, and the changes Odoo tracked (status, prices…), newest first.
class OrderLogSheet extends StatefulWidget {
  final String number;
  final Future<Either<Failure, List<OrderMessage>>> Function() load;

  const OrderLogSheet({super.key, required this.number, required this.load});

  static Future<void> show(
    BuildContext context, {
    required String number,
    required Future<Either<Failure, List<OrderMessage>>> Function() load,
  }) => showSalesSheet<void>(
    context,
    builder: (_) => FractionallySizedBox(heightFactor: 0.85, child: OrderLogSheet(number: number, load: load)),
  );

  @override
  State<OrderLogSheet> createState() => _OrderLogSheetState();
}

class _OrderLogSheetState extends State<OrderLogSheet> {
  late Future<Either<Failure, List<OrderMessage>>> _log = widget.load();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalesSheetHeader(title: l.salesLog, subtitle: widget.number),
        Expanded(
          child: FutureBuilder<Either<Failure, List<OrderMessage>>>(
            future: _log,
            builder: (context, snap) {
              final result = snap.data;
              if (result == null) return const SkeletonList();
              return result.fold(
                (failure) => SmartErrorState(
                  message: ErrorText.ofFailure(l, failure),
                  onRetry: () => setState(() => _log = widget.load()),
                ),
                (messages) => messages.isEmpty
                    ? Center(child: BodySmall(l.salesLogEmpty, color: AppColors.fgMuted))
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(
                          UISpace.paddingM,
                          UISpace.space2,
                          UISpace.paddingM,
                          MediaQuery.paddingOf(context).bottom + UISpace.space6,
                        ),
                        itemCount: messages.length,
                        separatorBuilder: (_, _) => const Divider(height: UISpace.space4, color: AppColors.borderDefault),
                        itemBuilder: (context, i) {
                          final m = messages[i];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(child: LabelBold(m.author.isEmpty ? '—' : m.author)),
                                  if (m.isNote) ...[
                                    DashboardTag.tone(text: l.salesLogNote, tone: DashboardTone.warning, size: DashboardTagSize.small),
                                    const SizedBox(width: UISpace.space2),
                                  ],
                                  Caption(DateTimeHelper.toDate(date: m.at, format: 'dd MMM yyyy, hh:mm a'), color: AppColors.fgMuted),
                                ],
                              ),
                              if (m.body.isNotEmpty) ...[
                                const SizedBox(height: UISpace.space1),
                                BodySmall(m.body),
                              ],
                              for (final c in m.changes) ...[
                                const SizedBox(height: UISpace.space1),
                                Caption(c, color: AppColors.fgMuted),
                              ],
                            ],
                          );
                        },
                      ),
              );
            },
          ),
        ),
      ],
    );
  }
}
