import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/common/connectivity/connectivity_cubit.dart';
import 'package:gbserp/core/common/connectivity/connectivity_state.dart';
import 'package:gbserp/core/di/service_locator.dart';
import 'package:gbserp/core/offline/download/offline_download_cubit.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// What each offline step is called on screen.
String offlineStepLabel(AppLocalizations l, String key) => switch (key) {
  'choices' => l.offlineStepChoices,
  'customers' => l.offlineStepCustomers,
  'products' => l.offlineStepProducts,
  'orders' => l.offlineStepOrders,
  'dashboard' => l.offlineStepDashboard,
  'notifications' => l.offlineStepNotifications,
  'profile' => l.offlineStepProfile,
  _ => key,
};

/// On the Home tab: starts the offline download when it is due (first time online, every 12 hours,
/// and when the phone comes back online), shows its progress while it runs — "Getting ready for
/// offline · Customers · 2 of 7" — and says "Ready to work offline" when it is done.
class OfflineDownloadBanner extends StatefulWidget {
  final EdgeInsetsGeometry padding;

  const OfflineDownloadBanner({super.key, this.padding = EdgeInsets.zero});

  @override
  State<OfflineDownloadBanner> createState() => _OfflineDownloadBannerState();
}

class _OfflineDownloadBannerState extends State<OfflineDownloadBanner> {
  final _cubit = sl<OfflineDownloadCubit>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cubit.maybeDownload());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return BlocListener<ConnectivityCubit, ConnectivityState>(
      // Back online: catch up if a download is due.
      listenWhen: (previous, current) => previous is ConnectivityOffline && current is ConnectivityOnline,
      listener: (_, _) => _cubit.maybeDownload(),
      child: BlocConsumer<OfflineDownloadCubit, OfflineDownloadState>(
        bloc: _cubit,
        listenWhen: (previous, current) => current.finished > previous.finished,
        listener: (context, _) => SmartToast.success(context, l.offlineDataReady),
        builder: (context, state) {
          const tone = SmartTone.info;
          final current = state.current;
          return AnimatedSize(
            duration: const Duration(milliseconds: 260),
            alignment: Alignment.topCenter,
            child: !state.running
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: widget.padding,
                    child: Container(
                      padding: const EdgeInsets.all(UISpace.space3),
                      decoration: BoxDecoration(
                        color: tone.soft,
                        borderRadius: UIRadius.lg,
                        border: Border.all(color: tone.strong.withValues(alpha: 0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.download_for_offline_outlined, color: tone.ink),
                              const SizedBox(width: UISpace.space3),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TitleSmall(l.offlineDataPreparing, color: tone.ink),
                                    BodySmall(
                                      [
                                        if (current != null) offlineStepLabel(l, current.key),
                                        l.offlineDataProgress(state.done, state.steps.length),
                                      ].join(' · '),
                                      color: AppColors.fgMuted,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: UISpace.space2),
                          ClipRRect(
                            borderRadius: UIRadius.pill,
                            child: LinearProgressIndicator(
                              value: state.progress == 0 ? null : state.progress,
                              minHeight: 6,
                              color: tone.strong,
                              backgroundColor: Colors.white.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

/// On the Sync page: what is on the phone for offline work, when it was brought, each part's
/// state, and "Download now".
class OfflineDataCard extends StatelessWidget {
  const OfflineDataCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cubit = sl<OfflineDownloadCubit>();
    final offline = context.select<ConnectivityCubit, bool>((c) => c.state is ConnectivityOffline);

    return BlocBuilder<OfflineDownloadCubit, OfflineDownloadState>(
      bloc: cubit,
      builder: (context, state) {
        final last = state.lastAt;
        return SmartCard(
          icon: Icons.download_for_offline_outlined,
          iconTone: SmartTone.success,
          title: l.offlineDataTitle,
          subtitle: last == null
              ? l.offlineDataNever
              : l.offlineDataLast(MaterialLocalizations.of(context).formatShortDate(last),
                  TimeOfDay.fromDateTime(last).format(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BodySmall(l.offlineDataBody, color: AppColors.fgMuted),
              const SizedBox(height: UISpace.space3),
              for (final step in state.steps)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: UISpace.space1),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 22,
                        height: 22,
                        child: switch (step.status) {
                          OfflineStepStatus.running => const Padding(
                            padding: EdgeInsets.all(3),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          OfflineStepStatus.done => const Icon(Icons.check_circle_rounded, size: 20, color: AppColors.success),
                          OfflineStepStatus.failed when step.unreachable => const Icon(
                            Icons.cloud_off_rounded,
                            size: 20,
                            color: AppColors.warning,
                          ),
                          OfflineStepStatus.failed => const Icon(Icons.error_rounded, size: 20, color: AppColors.danger),
                          OfflineStepStatus.waiting => Icon(
                            last == null ? Icons.radio_button_unchecked_rounded : Icons.check_circle_outline_rounded,
                            size: 20,
                            color: AppColors.fgFaint,
                          ),
                        },
                      ),
                      const SizedBox(width: UISpace.space3),
                      Expanded(child: BodySmall(offlineStepLabel(l, step.key))),
                      if (step.count != null) Caption(l.offlineStepCount(step.count!), color: AppColors.fgMuted),
                    ],
                  ),
                ),
              if (state.hasFailed && !state.running) ...[
                const SizedBox(height: UISpace.space2),
                // Out of reach is not an error: the saved copy is used and it tries again.
                state.onlyUnreachable
                    ? BodySmall(l.offlineDataUnreachable, color: AppColors.warning700)
                    : BodySmall(l.offlineDataFailed, color: AppColors.danger),
              ],
              const SizedBox(height: UISpace.space3),
              SmartButton.outline(
                label: offline ? l.syncWaitingForNetwork : (state.running ? l.offlineDataDownloading : l.offlineDataDownload),
                icon: offline ? Icons.wifi_off_rounded : Icons.download_rounded,
                loading: state.running,
                onPressed: offline || state.running ? null : cubit.download,
              ),
            ],
          ),
        );
      },
    );
  }
}
