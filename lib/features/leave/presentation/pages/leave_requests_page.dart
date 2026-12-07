import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:secondary_sales/core/di/service_locator.dart';
import 'package:secondary_sales/core/error/error_text.dart';
import 'package:secondary_sales/core/offline/presentation/widgets/offline_status_banner.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/routes/app_routes.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/leave/domain/entities/leave_request.dart';
import 'package:secondary_sales/features/leave/presentation/cubit/leave_requests_cubit.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// My leave requests: what the server has (or the copy saved on the phone), and on top the
/// applications still on the phone — "Not sent yet", or "Not accepted" with the server's reason.
class LeaveRequestsPage extends StatefulWidget {
  const LeaveRequestsPage({super.key});

  @override
  State<LeaveRequestsPage> createState() => _LeaveRequestsPageState();
}

class _LeaveRequestsPageState extends State<LeaveRequestsPage> {
  late final LeaveRequestsCubit _cubit = sl<LeaveRequestsCubit>()..load();

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _apply() async {
    final applied = await Navigator.of(context).pushNamed(AppRoutes.leaveApply);
    if (applied == true) await _cubit.load();
  }

  Future<void> _refresh() async {
    final l = AppLocalizations.of(context)!;
    final failure = await _cubit.load();
    if (mounted && failure != null && _cubit.state.requests != null) {
      SmartToast.warning(context, ErrorText.ofFailure(l, failure));
    }
  }

  static String _dates(AppLocalizations l, DateTime? from, DateTime? to) {
    if (from == null) return '';
    final format = DateFormat.MMMd(l.localeName);
    if (to == null || DateUtils.isSameDay(from, to)) return format.format(from);
    return '${format.format(from)} – ${format.format(to)}';
  }

  static (String, SmartTone) _status(AppLocalizations l, String status) => switch (status) {
    'approved' => (l.leaveStatusApproved, SmartTone.success),
    'rejected' => (l.leaveStatusRejected, SmartTone.danger),
    'cancelled' => (l.leaveStatusCancelled, SmartTone.neutral),
    _ => (l.leaveStatusPending, SmartTone.warning),
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;

    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: UISpace.space6, bottom: UISpace.space3),
      child: Text(title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault)),
    );

    return BlocBuilder<LeaveRequestsCubit, LeaveRequestsState>(
      bloc: _cubit,
      builder: (context, state) {
        final cached = state.requests;
        final requests = cached?.data;
        final savedAt = cached != null && cached.fromCache
            ? l.homeSummarySavedAt(DateFormat.jm(l.localeName).format(cached.savedAt))
            : null;

        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: SmartAppBar(title: l.leaveMyTitle, subtitle: savedAt),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _apply,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_rounded),
            label: Text(l.leaveApplyTitle),
          ),
          body: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                UISpace.paddingM,
                UISpace.space4,
                UISpace.paddingM,
                MediaQuery.paddingOf(context).bottom + UISpace.space16 * 2,
              ),
              children: [
                const OfflineStatusBanner(padding: EdgeInsets.only(bottom: UISpace.space4)),
                if (requests != null)
                  Row(
                    children: [
                      Expanded(child: _Count(value: requests.pending, label: l.leaveStatusPending, tone: SmartTone.warning)),
                      const SizedBox(width: UISpace.space3),
                      Expanded(child: _Count(value: requests.approved, label: l.leaveStatusApproved, tone: SmartTone.success)),
                      const SizedBox(width: UISpace.space3),
                      Expanded(child: _Count(value: requests.rejected, label: l.leaveStatusRejected, tone: SmartTone.danger)),
                    ],
                  ),

                if (state.queued.isNotEmpty) ...[
                  section(l.leaveWaitingTitle),
                  SmartCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final (i, item) in state.queued.indexed)
                          SmartListTile(
                            icon: item.failed ? Icons.sync_problem_rounded : Icons.cloud_upload_outlined,
                            tone: item.failed ? SmartTone.danger : SmartTone.info,
                            title: item.leaveType,
                            subtitle: item.failed && item.error != null
                                ? ErrorText.of(l, item.error!)
                                : '${_dates(l, item.fromDate, item.toDate)} · ${l.leaveDaysValue(item.numberOfDays)}',
                            status: SmartStatusChip(
                              label: item.failed ? l.leaveStatusFailed : l.leaveStatusWaiting,
                              tone: item.failed ? SmartTone.danger : SmartTone.info,
                            ),
                            divider: i < state.queued.length - 1,
                            // Retry or discard lives on the Sync page.
                            onTap: () => Navigator.of(context).pushNamed(AppRoutes.syncCenter),
                          ),
                      ],
                    ),
                  ),
                ],

                if (requests == null && state.loading)
                  const Padding(
                    padding: EdgeInsets.only(top: UISpace.space10),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (requests == null && state.failure != null)
                  SmartErrorState(message: ErrorText.ofFailure(l, state.failure!), onRetry: _cubit.load)
                else if (requests != null && requests.items.isEmpty && state.queued.isEmpty)
                  SmartEmptyState(
                    icon: Icons.beach_access_outlined,
                    title: l.leaveEmptyTitle,
                    message: l.leaveEmptyBody,
                  )
                else if (requests != null && requests.items.isNotEmpty) ...[
                  section(l.leaveMyTitle),
                  SmartCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final (i, item) in requests.items.indexed)
                          _RequestTile(
                            request: item,
                            dates: _dates(l, item.fromDate, item.toDate),
                            status: _status(l, item.status),
                            divider: i < requests.items.length - 1,
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RequestTile extends StatelessWidget {
  final LeaveRequest request;
  final String dates;
  final (String, SmartTone) status;
  final bool divider;

  const _RequestTile({required this.request, required this.dates, required this.status, required this.divider});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final (label, tone) = status;
    final parts = [
      dates,
      l.leaveDaysValue(request.numberOfDays),
      if (request.leaveRef.isNotEmpty) request.leaveRef,
    ].where((p) => p.isNotEmpty);

    return SmartListTile(
      icon: Icons.event_note_rounded,
      tone: tone,
      title: request.leaveType,
      subtitle: parts.join(' · '),
      status: SmartStatusChip(label: label, tone: tone),
      divider: divider,
    );
  }
}

class _Count extends StatelessWidget {
  final int value;
  final String label;
  final SmartTone tone;

  const _Count({required this.value, required this.label, required this.tone});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(UISpace.space3),
      decoration: BoxDecoration(
        gradient: Smart3D.inset(tone.soft),
        borderRadius: UIRadius.lg,
        border: Border.all(color: Smart3D.darken(tone.soft, 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$value', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: tone.ink)),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodySmall?.copyWith(color: AppColors.fgMuted)),
        ],
      ),
    );
  }
}
