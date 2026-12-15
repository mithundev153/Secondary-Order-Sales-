import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:gbserp/core/common/connectivity/connectivity_cubit.dart';
import 'package:gbserp/core/common/connectivity/connectivity_state.dart';
import 'package:gbserp/core/di/service_locator.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/offline/database/app_database.dart';
import 'package:gbserp/core/offline/presentation/widgets/offline_download_banner.dart';
import 'package:gbserp/core/offline/presentation/widgets/offline_status_banner.dart';
import 'package:gbserp/core/offline/sync/sync_cubit.dart';
import 'package:gbserp/core/offline/sync/sync_queue.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// The outbox, for the user: what is waiting, what the server turned down and why, and the
/// buttons to sync now, retry or discard.
class SyncCenterPage extends StatefulWidget {
  const SyncCenterPage({super.key});

  @override
  State<SyncCenterPage> createState() => _SyncCenterPageState();
}

class _SyncCenterPageState extends State<SyncCenterPage> {
  late final Stream<List<SyncTask>> _tasks = sl<SyncQueue>().watchAll();

  String _when(BuildContext context, DateTime time) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    final sameDay = now.year == time.year && now.month == time.month && now.day == time.day;
    return sameDay ? DateFormat.jm(locale).format(time) : DateFormat.MMMd(locale).add_jm().format(time);
  }

  Future<void> _openTask(SyncTask task) async {
    final l = AppLocalizations.of(context)!;
    final sync = context.read<SyncCubit>();

    final action = await showModalBottomSheet<_TaskAction>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheet) => _TaskSheet(task: task, when: _when(context, task.createdAt)),
    );
    if (!mounted || action == null) return;

    switch (action) {
      case _TaskAction.retry:
        await sync.retry(task.id);
        if (mounted) SmartToast.info(context, l.syncRetrying);
      case _TaskAction.discard:
        final sure = await SmartDialog.confirm(
          context: context,
          icon: Icons.delete_outline_rounded,
          tone: SmartTone.danger,
          title: l.syncDiscardTitle,
          message: l.syncDiscardMessage,
          confirmText: l.syncDiscard,
          cancelText: l.cancel,
        );
        if (sure ?? false) {
          await sync.discard(task.id);
          if (mounted) SmartToast.info(context, l.syncDiscarded);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final sync = context.watch<SyncCubit>().state;
    final offline = context.select<ConnectivityCubit, bool>((c) => c.state is ConnectivityOffline);
    final last = sync.lastSyncedAt;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: SmartAppBar(
        title: l.syncTitle,
        subtitle: last == null ? l.syncNeverSynced : l.syncLastSynced(_when(context, last)),
      ),
      body: StreamBuilder<List<SyncTask>>(
        stream: _tasks,
        builder: (context, snapshot) {
          final tasks = snapshot.data ?? const <SyncTask>[];

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => context.read<SyncCubit>().syncNow(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                UISpace.paddingM,
                UISpace.space4,
                UISpace.paddingM,
                MediaQuery.paddingOf(context).bottom + UISpace.space8,
              ),
              children: [
                const OfflineStatusBanner(openSyncPage: false, padding: EdgeInsets.only(bottom: UISpace.space4)),
                SmartCard(
                  icon: Icons.cloud_sync_outlined,
                  title: l.syncOutboxTitle,
                  subtitle: l.syncOutboxBody,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(child: _Figure(value: sync.pending, label: l.syncStatusWaiting, tone: SmartTone.info)),
                          const SizedBox(width: UISpace.space3),
                          Expanded(child: _Figure(value: sync.failed, label: l.syncStatusFailed, tone: SmartTone.danger)),
                        ],
                      ),
                      const SizedBox(height: UISpace.space4),
                      SmartButton.primary(
                        label: offline ? l.syncWaitingForNetwork : l.syncNow,
                        icon: offline ? Icons.wifi_off_rounded : Icons.sync_rounded,
                        loading: sync.syncing,
                        onPressed: offline || sync.isClear ? null : () => syncNowWithToast(context),
                      ),
                      if (sync.failed > 0) ...[
                        const SizedBox(height: UISpace.space3),
                        SmartButton.outline(
                          label: l.syncRetryAll,
                          icon: Icons.replay_rounded,
                          onPressed: () => context.read<SyncCubit>().retryAllFailed(),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: UISpace.space4),
                const OfflineDataCard(),
                const SizedBox(height: UISpace.space6),
                if (tasks.isEmpty && snapshot.hasData)
                  SmartEmptyState(icon: Icons.cloud_done_outlined, title: l.syncEmptyTitle, message: l.syncEmptyBody)
                else if (tasks.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: UISpace.space3),
                    child: Text(
                      l.syncChangesTitle(tasks.length),
                      style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault),
                    ),
                  ),
                  SmartCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (var i = 0; i < tasks.length; i++)
                          _TaskTile(
                            task: tasks[i],
                            when: _when(context, tasks[i].createdAt),
                            divider: i < tasks.length - 1,
                            onTap: () => _openTask(tasks[i]),
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: UISpace.space6),
                const _HowItWorks(),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Three steps in plain words: what happens offline, how it gets to the server, what to do when it
/// can't.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    Widget step(SmartTone tone, IconData icon, String title, String body) => Padding(
      padding: const EdgeInsets.only(bottom: UISpace.space4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: UISpace.space10,
            height: UISpace.space10,
            decoration: BoxDecoration(color: tone.soft, shape: BoxShape.circle),
            child: Icon(icon, size: 20, color: tone.ink),
          ),
          const SizedBox(width: UISpace.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitleSmall(title),
                const SizedBox(height: UISpace.space1),
                BodySmall(body, color: AppColors.fgMuted),
              ],
            ),
          ),
        ],
      ),
    );

    return SmartCard(
      icon: Icons.lightbulb_outline_rounded,
      iconTone: SmartTone.info,
      title: l.syncHowTitle,
      child: Column(
        children: [
          step(SmartTone.warning, Icons.cloud_off_rounded, l.syncHowOfflineTitle, l.syncHowOfflineBody),
          step(SmartTone.info, Icons.cloud_upload_rounded, l.syncHowOnlineTitle, l.syncHowOnlineBody),
          step(SmartTone.danger, Icons.sync_problem_rounded, l.syncHowFailedTitle, l.syncHowFailedBody),
        ],
      ),
    );
  }
}

enum _TaskAction { retry, discard }

/// How a queued change looks: what it is, its state, and why it failed.
class _TaskTile extends StatelessWidget {
  final SyncTask task;
  final String when;
  final bool divider;
  final VoidCallback onTap;

  const _TaskTile({required this.task, required this.when, required this.divider, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final (label, tone) = statusOf(l, task);
    final error = task.lastError;

    final subtitle = switch (task.status) {
      SyncTaskStatus.failed when error != null => ErrorText.of(l, error),
      _ when task.attempts > 0 => '$when · ${l.syncAttempts(task.attempts)}',
      _ => when,
    };

    return SmartListTile(
      icon: iconOf(task.method),
      tone: tone,
      title: titleOf(l, task),
      subtitle: subtitle,
      status: SmartStatusChip(label: label, tone: tone),
      divider: divider,
      onTap: onTap,
    );
  }

  static String titleOf(AppLocalizations l, SyncTask task) => switch (task) {
    // An order made offline: "New order · Falcon Textiles".
    SyncTask(entity: 'sale.order', :final label?) => l.syncOrderFor(label),
    // A new-customer request made offline: "New customer · Rahim Traders".
    SyncTask(entity: 'res.partner', :final label?) => l.syncCustomerFor(label),
    SyncTask(:final label?) => label,
    _ => '${_pretty(task.entity)} · ${_verb(l, task.method)}',
  };

  static IconData iconOf(String method) => switch (method) {
    'POST' => Icons.add_circle_outline_rounded,
    'DELETE' => Icons.delete_outline_rounded,
    _ => Icons.edit_outlined,
  };

  static (String, SmartTone) statusOf(AppLocalizations l, SyncTask task) => switch (task.status) {
    SyncTaskStatus.failed => (l.syncStatusFailed, SmartTone.danger),
    SyncTaskStatus.running => (l.syncStatusSyncing, SmartTone.info),
    SyncTaskStatus.pending => (l.syncStatusWaiting, SmartTone.warning),
  };

  static String _verb(AppLocalizations l, String method) => switch (method) {
    'POST' => l.syncVerbCreate,
    'DELETE' => l.syncVerbDelete,
    _ => l.syncVerbUpdate,
  };

  static String _pretty(String entity) {
    final words = entity.replaceAll(RegExp(r'[_-]+'), ' ').trim();
    return words.isEmpty ? entity : words[0].toUpperCase() + words.substring(1);
  }
}

/// A queued change in full, with what can be done to it.
class _TaskSheet extends StatelessWidget {
  final SyncTask task;
  final String when;

  const _TaskSheet({required this.task, required this.when});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final (label, tone) = _TaskTile.statusOf(l, task);
    final error = task.lastError;
    final failed = task.status == SyncTaskStatus.failed;

    return Container(
      margin: const EdgeInsets.all(UISpace.space3),
      padding: EdgeInsets.fromLTRB(
        UISpace.paddingM,
        UISpace.space5,
        UISpace.paddingM,
        UISpace.paddingM + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: UIRadius.xl,
        boxShadow: Smart3D.shadow(SmartDepth.high),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(_TaskTile.iconOf(task.method), color: tone.strong),
              const SizedBox(width: UISpace.space2),
              Expanded(
                child: Text(
                  _TaskTile.titleOf(l, task),
                  style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault),
                ),
              ),
              SmartStatusChip(label: label, tone: tone),
            ],
          ),
          const SizedBox(height: UISpace.space2),
          Text(
            task.attempts > 0 ? '$when · ${l.syncAttempts(task.attempts)}' : when,
            style: text.bodySmall?.copyWith(color: AppColors.fgMuted),
          ),
          if (error != null) ...[
            const SizedBox(height: UISpace.space3),
            Container(
              padding: const EdgeInsets.all(UISpace.space3),
              decoration: BoxDecoration(color: tone.soft, borderRadius: UIRadius.md),
              child: Text(ErrorText.of(l, error), style: text.bodyMedium?.copyWith(color: tone.ink, height: 1.4)),
            ),
          ],
          const SizedBox(height: UISpace.space5),
          if (failed) ...[
            SmartButton.primary(
              label: l.syncRetry,
              icon: Icons.replay_rounded,
              onPressed: () => Navigator.of(context).pop(_TaskAction.retry),
            ),
            const SizedBox(height: UISpace.space3),
          ],
          SmartButton.outline(
            label: l.syncDiscard,
            icon: Icons.delete_outline_rounded,
            onPressed: () => Navigator.of(context).pop(_TaskAction.discard),
          ),
        ],
      ),
    );
  }
}

/// A count with its label, raised in the tone's soft colour.
class _Figure extends StatelessWidget {
  final int value;
  final String label;
  final SmartTone tone;

  const _Figure({required this.value, required this.label, required this.tone});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space3),
      decoration: BoxDecoration(
        gradient: Smart3D.inset(tone.soft),
        borderRadius: UIRadius.lg,
        border: Border.all(color: Smart3D.darken(tone.soft, 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$value', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: tone.ink)),
          const SizedBox(height: UISpace.space0),
          Text(label, style: text.bodySmall?.copyWith(color: AppColors.fgMuted)),
        ],
      ),
    );
  }
}

/// "Sync now": what was set aside as failed goes back in line too, everything is sent at once, and
/// a toast says how it went — all sent, still waiting (server out of reach), or refused. Takes the
/// [context] it is called from, so it works from any widget.
Future<void> syncNowWithToast(BuildContext context) async {
  final l = AppLocalizations.of(context)!;
  final sync = context.read<SyncCubit>();
  if (sync.state.failed > 0) await sync.retryAllFailed();
  await sync.syncNow();
  // The counts arrive from the database a moment after the run.
  await Future<void>.delayed(const Duration(milliseconds: 300));
  if (!context.mounted) return;
  final after = sync.state;
  if (after.isClear) {
    SmartToast.success(context, l.syncHintClear);
  } else if (after.failed > 0) {
    SmartToast.error(context, l.syncHintFailed(after.failed));
  } else {
    SmartToast.info(context, l.syncHintPending(after.pending));
  }
}
