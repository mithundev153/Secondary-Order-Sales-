import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:primary_order/core/di/service_locator.dart';
import 'package:primary_order/core/error/error_text.dart';
import 'package:primary_order/core/presentation/smart/smart.dart';
import 'package:primary_order/core/theme/app_colors.dart';
import 'package:primary_order/core/utils/ui_spacing.dart';
import 'package:primary_order/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:primary_order/features/secondary_order/presentation/cubit/secondary_order_detail_cubit.dart';
import 'package:primary_order/features/secondary_order/presentation/pages/so_outlet_picker_page.dart';
import 'package:primary_order/features/secondary_order/presentation/widgets/so_widgets.dart';
import 'package:primary_order/l10n/app_localizations.dart';

/// One order: where it stands (a timeline — placed, confirmed, delivered, or cancelled with why),
/// the outlet, what is in it with its offers, what it comes to, payment and delivery date; and,
/// while the distributor hasn't confirmed it, "Cancel order".
///
/// Pops `true` when its status changed here, so the list reloads.
class SecondaryOrderDetailPage extends StatefulWidget {
  final int orderId;

  const SecondaryOrderDetailPage({super.key, required this.orderId});

  @override
  State<SecondaryOrderDetailPage> createState() => _SecondaryOrderDetailPageState();
}

class _SecondaryOrderDetailPageState extends State<SecondaryOrderDetailPage> {
  late final SecondaryOrderDetailCubit _cubit = sl<SecondaryOrderDetailCubit>()..load(widget.orderId);
  bool _changed = false;

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _cancel(SecondaryOrderDetail detail) async {
    final l = AppLocalizations.of(context)!;
    final sure = await SmartDialog.confirm(
      context: context,
      icon: Icons.cancel_outlined,
      tone: SmartTone.danger,
      title: l.soCancelTitle,
      message: l.soCancelMessage(detail.order.number),
      confirmText: l.soCancelConfirm,
      cancelText: l.soKeepOrder,
    );
    if (!(sure ?? false)) return;

    final failure = await _cubit.cancel();
    if (!mounted) return;
    if (failure != null) {
      SmartToast.error(context, ErrorText.ofFailure(l, failure));
    } else {
      _changed = true;
      SmartToast.success(context, l.soCancelled);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: BlocBuilder<SecondaryOrderDetailCubit, SecondaryOrderDetailState>(
        bloc: _cubit,
        builder: (context, state) {
          final detail = state.detail;

          return Scaffold(
            backgroundColor: AppColors.bg,
            appBar: SmartAppBar(
              title: detail?.order.number ?? l.soDetailTitle,
              subtitle: detail == null ? null : l.soDetailTitle,
              onBack: () => Navigator.of(context).pop(_changed),
            ),
            body: switch ((detail, state.failure)) {
              (null, final Failure failure) => SmartErrorState(
                message: ErrorText.ofFailure(l, failure),
                onRetry: () => _cubit.load(widget.orderId),
              ),
              (null, _) => const Center(child: CircularProgressIndicator()),
              (final SecondaryOrderDetail loaded, _) => RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => _cubit.load(widget.orderId),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  // Bottom: clear of the phone's navigation bar and of the Confirm receipt bar, with room
                  // for the last card's shadow, so nothing is cut off at the end of the scroll.
                  padding: EdgeInsets.fromLTRB(
                    UISpace.paddingM,
                    UISpace.space4,
                    UISpace.paddingM,
                    MediaQuery.paddingOf(context).bottom + UISpace.space10 * 2,
                  ),
                  children: [
                    _DetailHero(order: loaded.order),
                    const SizedBox(height: UISpace.space4),
                    SoOutletCard(outlet: loaded.order.outlet),
                    const SizedBox(height: UISpace.space4),
                    _Timeline(detail: loaded),
                    const SizedBox(height: UISpace.space4),
                    _Lines(detail: loaded),
                    const SizedBox(height: UISpace.space4),
                    SmartCard(
                      icon: Icons.calculate_outlined,
                      iconTone: SmartTone.success,
                      title: l.soTotalsTitle,
                      child: Column(
                        children: [
                          SoFactRow(label: l.soGross, value: money(loaded.order.gross)),
                          if (loaded.order.discount - loaded.invoiceDiscount > 0.004)
                            SoFactRow(
                              label: l.soProductDiscount,
                              value: '− ${money(loaded.order.discount - loaded.invoiceDiscount)}',
                            ),
                          if (loaded.invoiceDiscount > 0)
                            SoFactRow(label: l.soInvoiceDiscountPlain, value: '− ${money(loaded.invoiceDiscount)}'),
                          SoFactRow(label: l.soPaymentTitle, value: paymentLabel(l, loaded.order.payment)),
                          SoFactRow(
                            label: l.soDeliveryDate,
                            value: DateFormat.yMMMd(l.localeName).format(loaded.order.deliveryDate),
                          ),
                          const Divider(height: UISpace.space5),
                          SoFactRow(label: l.soNetPayable, value: money(loaded.order.net), strong: true),
                        ],
                      ),
                    ),
                    if (loaded.order.note.isNotEmpty) ...[
                      const SizedBox(height: UISpace.space4),
                      SmartCard(
                        icon: Icons.sticky_note_2_outlined,
                        iconTone: SmartTone.warning,
                        title: l.soNoteTitle,
                        subtitle: loaded.order.note,
                      ),
                    ],
                  ],
                ),
              ),
            },
            bottomNavigationBar:
                detail != null &&
                    (detail.order.status == SecondaryOrderStatus.placed ||
                        detail.order.status == SecondaryOrderStatus.savedOnPhone)
                ? SafeArea(
                    minimum: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space2, UISpace.paddingM, UISpace.space3),
                    child: SmartButton.danger(
                      label: l.soCancelConfirm,
                      icon: Icons.cancel_outlined,
                      loading: state.cancelling,
                      onPressed: state.cancelling ? null : () => _cancel(detail),
                    ),
                  )
                : null,
          );
        },
      ),
    );
  }
}

/// Total, status and date, on the status's colour.
class _DetailHero extends StatelessWidget {
  final SecondaryOrder order;

  const _DetailHero({required this.order});

  static const _radius = BorderRadius.all(Radius.circular(24));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final (status, tone) = soStatusLabel(l, order.status);

    return Smart3DBox(
      radius: _radius,
      depth: SmartDepth.high,
      lipColor: Smart3D.darken(tone.strong, 0.18),
      shadowTint: tone.strong,
      child: Container(
        padding: const EdgeInsets.all(UISpace.space5),
        decoration: BoxDecoration(gradient: Smart3D.surface(tone.strong, strength: 1.6), borderRadius: _radius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(soStatusIcon(order.status), color: Colors.white, size: 20),
                const SizedBox(width: UISpace.space2),
                Text(status, style: text.titleSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: UISpace.space3),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                money(order.net),
                style: text.displaySmall?.copyWith(fontWeight: FontWeight.w800, color: Colors.white),
              ),
            ),
            const SizedBox(height: UISpace.space1),
            Text(
              '${DateFormat.yMMMMd(l.localeName).add_jm().format(order.date)} · ${l.soCartSummary(order.lineCount, qtyText(order.totalQty))}',
              style: text.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Placed → Confirmed → Delivered, each with when and by whom; a step not reached yet is grey.
/// A cancelled order ends at Cancelled, with why; one made offline starts at "Saved on phone".
class _Timeline extends StatelessWidget {
  final SecondaryOrderDetail detail;

  const _Timeline({required this.detail});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final format = DateFormat.MMMd(l.localeName).add_jm();
    final cancelled = detail.order.status == SecondaryOrderStatus.cancelled;
    final offline = detail.eventOf(SecondaryOrderStatus.savedOnPhone) != null;

    final steps = <(SecondaryOrderStatus, String)>[
      if (offline) (SecondaryOrderStatus.savedOnPhone, l.soStatusSaved),
      (SecondaryOrderStatus.placed, l.soStatusPlaced),
      if (cancelled)
        (SecondaryOrderStatus.cancelled, l.soStatusCancelled)
      else ...[
        (SecondaryOrderStatus.confirmed, l.soStatusConfirmed),
        (SecondaryOrderStatus.delivered, l.soStatusDelivered),
      ],
    ];

    return SmartCard(
      icon: Icons.timeline_rounded,
      title: l.soTimelineTitle,
      child: Column(
        children: [
          for (final (i, (status, label)) in steps.indexed)
            _Step(
              label: label,
              event: detail.eventOf(status),
              tone: soStatusLabel(l, status).$2,
              last: i == steps.length - 1,
              waitingText: i == 0 ? '' : l.soStepWaiting,
              format: format,
            ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String label;
  final SecondaryOrderEvent? event;
  final SmartTone tone;
  final bool last;
  final String waitingText;
  final DateFormat format;

  const _Step({
    required this.label,
    required this.event,
    required this.tone,
    required this.last,
    required this.waitingText,
    required this.format,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final done = event != null;
    final color = done ? tone.strong : AppColors.borderStrong;
    final details = [
      if (event != null) format.format(event!.at),
      if (event != null && event!.by.isNotEmpty) event!.by,
    ].join(' · ');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    gradient: done ? Smart3D.surface(color) : null,
                    color: done ? null : AppColors.bgMuted,
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2),
                    boxShadow: done ? Smart3D.glow(color, alpha: 0.3, blur: 8) : null,
                  ),
                  child: done ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: UISpace.space1),
                      color: done ? color : AppColors.borderDefault,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: UISpace.space3),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : UISpace.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: done ? AppColors.fgDefault : AppColors.fgMuted,
                    ),
                  ),
                  if (details.isNotEmpty || waitingText.isNotEmpty)
                    Text(
                      done ? details : waitingText,
                      style: text.bodySmall?.copyWith(color: AppColors.fgMuted),
                    ),
                  if (event != null && event!.note.isNotEmpty) ...[
                    const SizedBox(height: UISpace.space1Half),
                    Container(
                      padding: const EdgeInsets.all(UISpace.space2Half),
                      decoration: BoxDecoration(color: tone.soft, borderRadius: UIRadius.md),
                      child: Text(event!.note, style: text.bodySmall?.copyWith(color: tone.ink, height: 1.4)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What the order holds: each product with qty × price, its offer (free pieces or money off), and
/// the line's amount.
class _Lines extends StatelessWidget {
  final SecondaryOrderDetail detail;

  const _Lines({required this.detail});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;

    return SmartCard(
      icon: Icons.list_alt_rounded,
      title: l.soLinesTitle,
      subtitle: l.soCartSummary(detail.lines.length, qtyText(detail.order.totalQty)),
      padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.paddingM, UISpace.paddingM, UISpace.space2),
      child: Column(
        children: [
          for (final (i, line) in detail.lines.indexed)
            Container(
              padding: const EdgeInsets.symmetric(vertical: UISpace.space3),
              decoration: BoxDecoration(
                border: i < detail.lines.length - 1
                    ? const Border(bottom: BorderSide(color: AppColors.borderDefault))
                    : null,
              ),
              child: Row(
                children: [
                  SoProductBadge(name: line.productName, categoryId: line.productCode.hashCode, size: 40),
                  const SizedBox(width: UISpace.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          line.productName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.fgDefault),
                        ),
                        Text(
                          '${line.productCode} · ${qtyText(line.qty)} ${line.packName} × ${money(line.unitPrice)}',
                          style: text.bodySmall?.copyWith(color: AppColors.fgMuted),
                        ),
                        if (line.freeQty > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: UISpace.space1),
                            child: SoOfferChip(label: l.soFreeGot(qtyText(line.freeQty))),
                          )
                        else if (line.discount > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: UISpace.space1),
                            child: SoOfferChip(label: l.soDiscountGot(money(line.discount))),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: UISpace.space2),
                  Text(
                    money(line.net),
                    style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
