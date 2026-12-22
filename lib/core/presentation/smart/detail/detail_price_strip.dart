import 'package:flutter/material.dart';
import 'package:gbserp/core/presentation/smart/detail/count_up_text.dart';
import 'package:gbserp/core/presentation/smart/detail/detail_amount_tap.dart';
import 'package:gbserp/core/presentation/smart/texts/bodys.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';

/// The tinted strip under an order line: the [quantity] in bold then the muted [rate] — "12 Pcs
/// × DP ৳120.00" — the [total] at the end, and an optional [footer] under them such as a discount
/// and the price before it.
class DetailPriceStrip extends StatelessWidget {
  /// [AppColors.tradeOfferBg] for a free gift.
  final Color fill;
  final String quantity;

  /// Empty leaves it out.
  final String rate;
  final String total;

  /// The [total] as a number, with [fullFormat]: a tap on a total written short (৳ 2.21 L) then
  /// shows it in full. Either null leaves the total as it is.
  final double? totalAmount;
  final String Function(double amount)? fullFormat;
  final Color totalColor;
  final Widget? footer;

  const DetailPriceStrip({
    super.key,
    this.fill = AppColors.bg,
    required this.quantity,
    required this.rate,
    required this.total,
    this.totalAmount,
    this.fullFormat,
    this.totalColor = AppColors.fgDefault,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final below = footer;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space2Half),
      decoration: BoxDecoration(color: fill, borderRadius: UIRadius.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              // One text, bold quantity then muted rate, so a long pair gives way to the total.
              Expanded(
                child: CountUpText(
                  quantity,
                  builder: (q) => Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: q,
                        style: textTheme.labelLarge?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w600),
                      ),
                      if (rate.isNotEmpty)
                        TextSpan(
                          text: ' $rate',
                          style: textTheme.labelSmall?.copyWith(color: AppColors.fgMuted),
                        ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                ),
              ),
              const SizedBox(width: UISpace.space2),
              DetailAmountTap(
                amount: totalAmount,
                fullFormat: fullFormat,
                shown: total,
                child: CountUpText(total, builder: (t) => LabelBold(t, color: totalColor, maxLines: 1)),
              ),
            ],
          ),
          if (below != null) ...[const SizedBox(height: UISpace.space1), below],
        ],
      ),
    );
  }
}
