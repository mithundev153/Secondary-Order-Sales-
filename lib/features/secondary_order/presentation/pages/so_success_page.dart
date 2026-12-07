import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:primary_order/core/presentation/smart/smart.dart';
import 'package:primary_order/core/routes/app_routes.dart';
import 'package:primary_order/core/theme/app_colors.dart';
import 'package:primary_order/core/utils/ui_spacing.dart';
import 'package:primary_order/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:primary_order/features/secondary_order/presentation/widgets/so_widgets.dart';
import 'package:primary_order/l10n/app_localizations.dart';

/// The order went in (or, offline, is saved on the phone): a big tick, its number and status, the
/// outlet, what it comes to, and where to go next.
class SoSuccessPage extends StatelessWidget {
  final SecondaryOrder order;

  const SoSuccessPage({super.key, required this.order});

  void _toDashboard(BuildContext context) =>
      Navigator.of(context).popUntil((route) => route.settings.name == AppRoutes.dashboard || route.isFirst);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final (status, tone) = soStatusLabel(l, order.status);
    final when = DateFormat.yMMMd(l.localeName).add_jm().format(order.date);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _toDashboard(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space10, UISpace.paddingM, UISpace.space6),
            children: [
              Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.6, end: 1),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutBack,
                  builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
                  child: Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      gradient: Smart3D.surface(AppColors.success, strength: 1.6),
                      shape: BoxShape.circle,
                      boxShadow: Smart3D.glow(AppColors.success, alpha: 0.4, blur: 32),
                    ),
                    child: const Icon(Icons.check_rounded, size: 64, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: UISpace.space6),
              Text(
                l.soSuccessTitle,
                textAlign: TextAlign.center,
                style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault),
              ),
              const SizedBox(height: UISpace.space2),
              Text(
                // Made offline: it is on the phone and goes out by itself.
                order.status == SecondaryOrderStatus.savedOnPhone ? l.soSuccessOfflineBody : l.soSuccessBody,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: AppColors.fgMuted, height: 1.45),
              ),
              const SizedBox(height: UISpace.space4),
              Center(child: SmartStatusChip(label: status, tone: tone)),
              const SizedBox(height: UISpace.space6),
              SmartCard(
                icon: Icons.receipt_long_rounded,
                title: order.number,
                subtitle: when,
                child: Column(
                  children: [
                    SoFactRow(label: l.soOutlet, value: order.outlet.name),
                    SoFactRow(label: l.soFigureLines, value: '${order.lineCount}'),
                    SoFactRow(label: l.soFigureQty, value: qtyText(order.totalQty)),
                    if (order.note.isNotEmpty) SoFactRow(label: l.soNoteTitle, value: order.note),
                    SoFactRow(label: l.soPaymentTitle, value: paymentLabel(l, order.payment)),
                    SoFactRow(label: l.soDeliveryDate, value: DateFormat.yMMMd(l.localeName).format(order.deliveryDate)),
                    if (order.discount > 0) SoFactRow(label: l.soDiscountTotal, value: '− ${money(order.discount)}'),
                    const Divider(height: UISpace.space5),
                    SoFactRow(label: l.soNetPayable, value: money(order.net), strong: true),
                  ],
                ),
              ),
              const SizedBox(height: UISpace.space8),
              SmartButton.primary(
                label: l.soBackToDashboard,
                icon: Icons.home_rounded,
                onPressed: () => _toDashboard(context),
              ),
              const SizedBox(height: UISpace.space3),
              SmartButton.outline(
                label: l.soOrdersTitle,
                icon: Icons.receipt_long_rounded,
                onPressed: () => Navigator.of(context).pushReplacementNamed(AppRoutes.soOrders),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
