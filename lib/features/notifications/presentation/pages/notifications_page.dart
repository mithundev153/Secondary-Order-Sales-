import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/routes/app_routes.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/notifications/domain/entities/app_notification.dart';
import 'package:gbserp/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// Every notification, newest first: an All / Unread switch on top, then Today and Earlier, each
/// notification its own card. An unread one is white with a brand edge and a dot; a read one sits
/// back on the page colour. Tapping marks it read and opens the order. Pull to refresh.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool _unreadOnly = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<NotificationsCubit>();

    return BlocBuilder<NotificationsCubit, NotificationsState>(
      builder: (context, state) {
        final shown = [for (final n in state.items) if (!_unreadOnly || !n.read) n];
        final today = DateUtils.dateOnly(DateTime.now());
        final todays = [for (final n in shown) if (!n.at.isBefore(today)) n];
        final earlier = [for (final n in shown) if (n.at.isBefore(today)) n];

        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: PrimaryAppBarWidget(
            title: l.notificationsTitle,
            subtitle: state.unread > 0 ? l.notificationsUnread(state.unread) : null,
            actions: [
              if (state.unread > 0)
                IconButton(
                  tooltip: l.notificationsMarkAllRead,
                  onPressed: cubit.markAllRead,
                  icon: const Icon(Icons.done_all_rounded),
                ),
            ],
          ),
          body: switch (state) {
            NotificationsState(items: [], loading: true) => const SmartSkeletonList(),
            NotificationsState(items: [], failure: final failure?) => SmartErrorState(
              message: ErrorText.ofFailure(l, failure),
              onRetry: cubit.load,
            ),
            _ => RefreshIndicator(
              color: AppColors.primary,
              onRefresh: cubit.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  UISpace.paddingM,
                  UISpace.space4,
                  UISpace.paddingM,
                  MediaQuery.paddingOf(context).bottom + UISpace.space8,
                ),
                children: [
                  if (state.items.isNotEmpty) ...[
                    DashboardSegmentedControl(
                      labels: [
                        l.notificationsAll,
                        state.unread > 0 ? '${l.notificationsUnreadTab} (${state.unread})' : l.notificationsUnreadTab,
                      ],
                      selected: _unreadOnly ? 1 : 0,
                      onSelected: (i) => setState(() => _unreadOnly = i == 1),
                    ),
                    const SizedBox(height: UISpace.space5),
                  ],
                  if (shown.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: UISpace.space10),
                      child: SmartEmptyState(
                        icon: _unreadOnly ? Icons.mark_email_read_outlined : Icons.notifications_none_rounded,
                        title: _unreadOnly ? l.notificationsAllReadTitle : l.notificationsEmptyTitle,
                        message: _unreadOnly ? l.notificationsAllReadBody : l.notificationsEmptyBody,
                      ),
                    ),
                  if (todays.isNotEmpty) ...[
                    _SectionLabel(title: l.notificationsToday, count: todays.length),
                    for (final n in todays) _NotificationCard(notification: n),
                  ],
                  if (earlier.isNotEmpty) ...[
                    if (todays.isNotEmpty) const SizedBox(height: UISpace.space3),
                    _SectionLabel(title: l.notificationsEarlier, count: earlier.length),
                    for (final n in earlier) _NotificationCard(notification: n),
                  ],
                ],
              ),
            ),
          },
        );
      },
    );
  }
}

/// "TODAY · 3" above its cards.
class _SectionLabel extends StatelessWidget {
  final String title;
  final int count;

  const _SectionLabel({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: UISpace.space1, bottom: UISpace.space3),
      child: Row(
        children: [
          CaptionBold(title.toUpperCase(), color: AppColors.fgMuted),
          const SizedBox(width: UISpace.space2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: UISpace.space2, vertical: 1),
            decoration: const BoxDecoration(color: AppColors.bgMuted, borderRadius: UIRadius.pill),
            child: CaptionBold('$count', color: AppColors.fgMuted),
          ),
        ],
      ),
    );
  }
}

/// One notification as its own card: a tinted icon, the title with its time, the text, and the
/// order it is about. Unread: white, a brand edge and a dot. Read: flat on the page colour.
class _NotificationCard extends StatelessWidget {
  final AppNotification notification;

  const _NotificationCard({required this.notification});

  static (IconData, SmartTone) _look(NotificationKind kind) => switch (kind) {
    NotificationKind.orderDraft => (Icons.edit_note_rounded, SmartTone.neutral),
    NotificationKind.orderSubmitted => (Icons.send_rounded, SmartTone.info),
    NotificationKind.orderApproved => (Icons.check_circle_outline_rounded, SmartTone.success),
    NotificationKind.orderCancelled => (Icons.cancel_outlined, SmartTone.danger),
    NotificationKind.zonalApproval => (Icons.account_tree_outlined, SmartTone.info),
    NotificationKind.deliveryApproved => (Icons.local_shipping_outlined, SmartTone.success),
    NotificationKind.needsAcceptance => (Icons.rule_rounded, SmartTone.warning),
  };

  static (String, String) _text(AppLocalizations l, AppNotification n) => switch (n.kind) {
    NotificationKind.orderDraft => (l.notifyDraftTitle, l.notifyDraftBody(n.orderNumber, n.customerName)),
    NotificationKind.orderSubmitted => (l.notifySubmittedTitle, l.notifySubmittedBody(n.orderNumber, n.customerName)),
    NotificationKind.orderApproved => (l.notifyApprovedTitle, l.notifyApprovedBody(n.orderNumber, n.customerName)),
    NotificationKind.orderCancelled => (l.notifyCancelledTitle, l.notifyCancelledBody(n.orderNumber, n.customerName)),
    NotificationKind.zonalApproval => (l.notifyZonalTitle, l.notifyZonalBody(n.orderNumber, n.customerName)),
    NotificationKind.deliveryApproved => (l.notifyDeliveryTitle, l.notifyDeliveryBody(n.orderNumber, n.customerName)),
    NotificationKind.needsAcceptance => (l.notifyAcceptanceTitle, l.notifyAcceptanceBody(n.orderNumber, n.count)),
  };

  /// "Just now", "12 min ago", "3:40 PM" today; "Dec 9, 3:40 PM" before.
  static String _when(AppLocalizations l, DateTime at) {
    final now = DateTime.now();
    final ago = now.difference(at);
    if (ago.inMinutes < 1) return l.notificationsJustNow;
    if (ago.inMinutes < 60) return l.notificationsMinutesAgo(ago.inMinutes);
    if (DateUtils.isSameDay(at, now)) return DateFormat('h:mm a', l.localeName).format(at);
    return DateFormat('MMM d, h:mm a', l.localeName).format(at);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final n = notification;
    final (icon, tone) = _look(n.kind);
    final (title, body) = _text(l, n);
    final unread = !n.read;

    return Padding(
      padding: const EdgeInsets.only(bottom: UISpace.space3),
      child: SmartPressable(
        onTap: () {
          context.read<NotificationsCubit>().markRead(n.id);
          Navigator.of(context).pushNamed(AppRoutes.salesOrderDetail, arguments: n.orderId);
        },
        child: Container(
          padding: const EdgeInsets.all(UISpace.space4),
          decoration: BoxDecoration(
            color: unread ? AppColors.bgDefault : AppColors.bgDefault.withValues(alpha: 0.6),
            borderRadius: UIRadius.lg,
            border: Border.all(color: unread ? AppColors.brand100 : AppColors.borderDefault),
            boxShadow: unread ? Smart3D.shadow(SmartDepth.low, tint: AppColors.primary) : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: tone.soft, borderRadius: UIRadius.md),
                child: Icon(icon, color: tone.ink, size: 22),
              ),
              const SizedBox(width: UISpace.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: unread
                              ? LabelBold(title, maxLines: 1, overflow: TextOverflow.ellipsis)
                              : Label(title, color: AppColors.fgSoft, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        const SizedBox(width: UISpace.space2),
                        Caption(_when(l, n.at), color: unread ? AppColors.primary : AppColors.fgMuted),
                        if (unread) ...[
                          const SizedBox(width: UISpace.space1Half),
                          Container(
                            margin: const EdgeInsets.only(top: 4),
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: UISpace.space1),
                    BodySmall(
                      body,
                      color: unread ? AppColors.fgSoft : AppColors.fgMuted,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: UISpace.space2),
                    // The order it is about, as a small tag.
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: UISpace.space2, vertical: 3),
                      decoration: const BoxDecoration(color: AppColors.bgMuted, borderRadius: UIRadius.pill),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.receipt_long_outlined, size: 12, color: AppColors.fgMuted),
                          const SizedBox(width: UISpace.space1),
                          Flexible(
                            child: CaptionBold(
                              n.orderNumber,
                              color: AppColors.fgSoft,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
