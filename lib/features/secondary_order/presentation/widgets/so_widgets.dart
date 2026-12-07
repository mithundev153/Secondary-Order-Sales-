import 'package:flutter/material.dart';
import 'package:primary_order/core/presentation/smart/smart.dart';
import 'package:primary_order/core/theme/app_colors.dart';
import 'package:primary_order/core/utils/app_number_format.dart';
import 'package:primary_order/core/utils/ui_spacing.dart';
import 'package:primary_order/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:primary_order/l10n/app_localizations.dart';

/// `৳1,250.00`
String money(double amount) => '৳${AppNumberFormat.currency.format(amount)}';

/// `12` or `2.5`
String qtyText(double qty) => AppNumberFormat.formatQuantity(qty);

/// The words and colour of an order's status.
(String, SmartTone) soStatusLabel(AppLocalizations l, SecondaryOrderStatus status) => switch (status) {
  SecondaryOrderStatus.savedOnPhone => (l.soStatusSaved, SmartTone.neutral),
  SecondaryOrderStatus.placed => (l.soStatusPlaced, SmartTone.warning),
  SecondaryOrderStatus.confirmed => (l.soStatusConfirmed, SmartTone.info),
  SecondaryOrderStatus.delivered => (l.soStatusDelivered, SmartTone.success),
  SecondaryOrderStatus.cancelled => (l.soStatusCancelled, SmartTone.danger),
};

IconData soStatusIcon(SecondaryOrderStatus status) => switch (status) {
  SecondaryOrderStatus.savedOnPhone => Icons.cloud_upload_outlined,
  SecondaryOrderStatus.placed => Icons.hourglass_top_rounded,
  SecondaryOrderStatus.confirmed => Icons.verified_rounded,
  SecondaryOrderStatus.delivered => Icons.local_shipping_rounded,
  SecondaryOrderStatus.cancelled => Icons.cancel_rounded,
};

/// A raised − qty + stepper. The number is tappable, to type a large quantity.
class SoQtyStepper extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;
  final bool compact;

  const SoQtyStepper({super.key, required this.value, required this.onChanged, this.compact = false});

  Future<void> _type(BuildContext context) async {
    // The dialog owns its text controller: disposing one here, as soon as showDialog returns,
    // would pull it from under the field while the dialog is still animating out.
    final typed = await showDialog<double>(context: context, builder: (_) => _QtyDialog(initial: value));
    if (typed != null && typed >= 0) onChanged(typed);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final size = compact ? 32.0 : 38.0;
    final active = value > 0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SmartIconButton(
          icon: active && value <= 1 ? Icons.delete_outline_rounded : Icons.remove_rounded,
          size: size,
          tone: active ? SmartTone.danger : SmartTone.neutral,
          onPressed: active ? () => onChanged(value - 1 < 0 ? 0 : value - 1) : null,
        ),
        InkWell(
          borderRadius: UIRadius.md,
          onTap: () => _type(context),
          child: SizedBox(
            width: compact ? 40 : 48,
            height: size,
            child: Center(
              child: Text(
                qtyText(value),
                style: text.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: active ? AppColors.primary : AppColors.fgMuted,
                ),
              ),
            ),
          ),
        ),
        SmartIconButton(
          icon: Icons.add_rounded,
          size: size,
          tone: SmartTone.brand,
          onPressed: () => onChanged(value + 1),
        ),
      ],
    );
  }
}

/// Asks for a quantity. Returns it, or null when cancelled.
class _QtyDialog extends StatefulWidget {
  final double initial;

  const _QtyDialog({required this.initial});

  @override
  State<_QtyDialog> createState() => _QtyDialogState();
}

class _QtyDialogState extends State<_QtyDialog> {
  late final _controller = TextEditingController(text: widget.initial == 0 ? '' : qtyText(widget.initial));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done() => Navigator.of(context).pop(double.tryParse(_controller.text.replaceAll(',', '').trim()));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l.soEnterQty),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(border: OutlineInputBorder()),
        onSubmitted: (_) => _done(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.cancel)),
        FilledButton(onPressed: _done, child: Text(l.okay)),
      ],
    );
  }
}

/// The product's packs as small pills; the picked one raised in brand colour.
class SoPackPicker extends StatelessWidget {
  final List<SoPack> packs;
  final SoPack selected;
  final ValueChanged<SoPack> onSelected;

  const SoPackPicker({super.key, required this.packs, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    if (packs.length < 2) {
      return Text(selected.name, style: text.labelMedium?.copyWith(color: AppColors.fgMuted));
    }
    return Wrap(
      spacing: UISpace.space1Half,
      runSpacing: UISpace.space1Half,
      children: [
        for (final pack in packs)
          SmartPressable(
            onTap: () => onSelected(pack),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: UISpace.space2Half, vertical: UISpace.space1),
              decoration: BoxDecoration(
                gradient: pack == selected ? Smart3D.surface(AppColors.primary) : Smart3D.inset(AppColors.bgMuted),
                borderRadius: UIRadius.pill,
                boxShadow: pack == selected ? Smart3D.glow(AppColors.primary, alpha: 0.25, blur: 8) : null,
              ),
              child: Text(
                pack.name,
                style: text.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: pack == selected ? Colors.white : AppColors.fgMuted,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A rounded square with the product's initials, coloured by its category.
class SoProductBadge extends StatelessWidget {
  final String name;
  final int categoryId;
  final double size;

  const SoProductBadge({super.key, required this.name, required this.categoryId, this.size = 48});

  static const _tones = [SmartTone.brand, SmartTone.success, SmartTone.warning, SmartTone.info, SmartTone.danger];

  @override
  Widget build(BuildContext context) {
    final tone = _tones[categoryId % _tones.length];
    final words = name.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final initials = words.take(2).map((w) => w[0].toUpperCase()).join();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: Smart3D.surface(tone.soft, strength: 1.8),
        borderRadius: UIRadius.md,
        border: Border.all(color: Smart3D.darken(tone.soft, 0.06)),
      ),
      foregroundDecoration: Smart3D.sheen(UIRadius.md, alpha: 0.6),
      child: Center(
        child: Text(
          initials,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: tone.ink),
        ),
      ),
    );
  }
}

/// A label and a value on one line, for totals and order facts.
class SoFactRow extends StatelessWidget {
  final String label;
  final String value;
  final bool strong;

  const SoFactRow({super.key, required this.label, required this.value, this.strong = false});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final style = strong
        ? text.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault)
        : text.bodyMedium?.copyWith(color: AppColors.fgMuted);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: UISpace.space1),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(
            value,
            style: strong ? style : text.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.fgDefault),
          ),
        ],
      ),
    );
  }
}

/// The raised bar at the bottom: what the cart holds and the one next step.
class SoCartBar extends StatelessWidget {
  final int lineCount;
  final double totalQty;
  final double total;
  final String buttonLabel;
  final IconData buttonIcon;
  final bool loading;
  final VoidCallback? onPressed;

  const SoCartBar({
    super.key,
    required this.lineCount,
    required this.totalQty,
    required this.total,
    required this.buttonLabel,
    required this.buttonIcon,
    this.loading = false,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.fromLTRB(
        UISpace.paddingM,
        UISpace.space3,
        UISpace.paddingM,
        UISpace.space3 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgDefault,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: Smart3D.shadow(SmartDepth.high),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.soCartSummary(lineCount, qtyText(totalQty)),
                  style: text.bodySmall?.copyWith(color: AppColors.fgMuted),
                ),
                const SizedBox(height: UISpace.space0),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    money(total),
                    style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: UISpace.space3),
          SmartButton.primary(
            label: buttonLabel,
            trailingIcon: buttonIcon,
            expand: false,
            size: SmartButtonSize.md,
            loading: loading,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}

/// "Cash" / "Credit".
String paymentLabel(AppLocalizations l, PaymentType payment) =>
    payment == PaymentType.cash ? l.soPaymentCash : l.soPaymentCredit;

/// The offer in a few words: "Buy 12 get 1" or "5% off from 12".
String offerText(AppLocalizations l, ProductOffer offer) => offer.isFreeGoods
    ? l.soOfferFreeGoods(qtyText(offer.forEach), qtyText(offer.freeQty))
    : offer.forEach > 1
    ? l.soOfferDiscountFrom(qtyText(offer.percent), qtyText(offer.forEach))
    : l.soOfferDiscount(qtyText(offer.percent));

/// A small amber ribbon with a gift icon and the offer, for a product card or a line.
class SoOfferChip extends StatelessWidget {
  final String label;

  const SoOfferChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space2, vertical: UISpace.space0),
      decoration: BoxDecoration(
        gradient: Smart3D.surface(SmartTone.warning.soft, strength: 1.8),
        borderRadius: UIRadius.pill,
        border: Border.all(color: Smart3D.darken(SmartTone.warning.soft, 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.card_giftcard_rounded, size: 12, color: SmartTone.warning.ink),
          const SizedBox(width: UISpace.space1),
          Text(label, style: text.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: SmartTone.warning.ink)),
        ],
      ),
    );
  }
}
