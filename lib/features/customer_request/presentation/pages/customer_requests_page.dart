import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/di/service_locator.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/routes/app_routes.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/date_time_helper.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/customer_request/domain/entities/customer_request.dart';
import 'package:gbserp/features/customer_request/presentation/cubit/customer_request_cubits.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// "My customer requests": the new customers the user asked for and where each stands — on the
/// phone, waiting for approval, approved (orderable now) or turned down. "New customer" opens the
/// request form.
class CustomerRequestsPage extends StatefulWidget {
  const CustomerRequestsPage({super.key});

  @override
  State<CustomerRequestsPage> createState() => _CustomerRequestsPageState();
}

class _CustomerRequestsPageState extends State<CustomerRequestsPage> {
  late final CustomerRequestsCubit _cubit = sl<CustomerRequestsCubit>()..load();

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _newRequest() async {
    final sent = await Navigator.of(context).pushNamed(AppRoutes.customerRequestForm);
    if (sent == true && mounted) await _cubit.load();
  }

  static (String, SmartTone, IconData) _look(AppLocalizations l, CustomerRequestStatus status) => switch (status) {
    CustomerRequestStatus.onPhone => (l.customerRequestStatusOnPhone, SmartTone.info, Icons.cloud_upload_outlined),
    CustomerRequestStatus.pending => (l.customerRequestStatusPending, SmartTone.warning, Icons.hourglass_top_rounded),
    CustomerRequestStatus.approved => (l.customerRequestStatusApproved, SmartTone.success, Icons.verified_outlined),
    CustomerRequestStatus.rejected => (l.customerRequestStatusRejected, SmartTone.danger, Icons.block_rounded),
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: PrimaryAppBarWidget(title: l.customerRequestsTitle),
      body: ScrollCollapsingFab(
        icon: Icons.add_business_outlined,
        label: l.customerRequestNew,
        onPressed: _newRequest,
        // No bottom bar on this page: lift the button clear of the phone's navigation bar.
        lift: UISpace.space4,
        child: BlocBuilder<CustomerRequestsCubit, CustomerRequestsState>(
          bloc: _cubit,
          builder: (context, state) {
            if (state.loading && state.requests.isEmpty) return const Center(child: CircularProgressIndicator());
            if (state.failure case final failure? when state.requests.isEmpty) {
              return SmartErrorState(message: ErrorText.ofFailure(l, failure), onRetry: _cubit.load);
            }
            // Nothing yet: the message in the middle of the page (the button is below already).
            if (state.requests.isEmpty) {
              return RefreshIndicator(
                onRefresh: _cubit.load,
                child: LayoutBuilder(
                  builder: (context, box) => ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: box.maxHeight,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: UISpace.paddingM),
                            child: SmartEmptyState(
                              icon: Icons.storefront_outlined,
                              title: l.customerRequestsEmpty,
                              message: l.customerRequestsEmptyHint,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: _cubit.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space4, UISpace.paddingM, 120),
                children: [
                  Caption(l.customerRequestsHint, color: AppColors.fgMuted),
                  const SizedBox(height: UISpace.space3),
                  SmartCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final (i, r) in state.requests.indexed)
                          Builder(
                            builder: (context) {
                              final (label, tone, icon) = _look(l, r.status);
                              return SmartListTile(
                                icon: icon,
                                tone: tone,
                                title: r.code.isEmpty ? r.name : '[${r.code}] ${r.name}',
                                subtitle: [
                                  r.mobile,
                                  r.address,
                                  DateTimeHelper.toDate(date: r.date),
                                ].where((s) => s.isNotEmpty).join(' · '),
                                status: SmartStatusChip(label: label, tone: tone),
                                divider: i > 0,
                                onTap: r.status == CustomerRequestStatus.onPhone
                                    ? () => Navigator.of(context).pushNamed(AppRoutes.syncCenter)
                                    : null,
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
