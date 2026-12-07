import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_amount_tooltip.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_count_up.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/asset_icons.dart';
import 'package:secondary_sales/core/utils/date_time_helper.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// The figure a v2 detail header leads with — the net payable, grand total or order total — over
/// its [label], beside the date and time the order was placed.
///
/// A cancelled order's figure is struck through and faded ([struck]).
class DetailHeroAmount extends StatelessWidget {
  final String label;
  final double amount;

  /// How [amount] reads, e.g. "৳1,720.00".
  final String Function(double amount) format;

  /// The figure in full (৳ 1,02,45,230.00), for a [format] that shortens it to lakh or crore. A
  /// tap on the figure then shows it in full; null, or the same text as [format], leaves the
  /// figure as it is.
  final String Function(double amount)? fullFormat;

  /// Counts the figure up from zero as the page arrives.
  final bool countUp;
  final bool struck;

  /// When the order was placed, or — for one still being taken — now. Null leaves the date out.
  final DateTime? date;

  /// How [date] reads beside the calendar: "05 Oct 2026" unless the page writes its dates otherwise.
  final String dateFormat;

  /// Words the time under the date — "Received 3:30 PM" — when it says more than the time alone.
  final String Function(String time)? timeLabel;

  const DetailHeroAmount({
    super.key,
    required this.label,
    required this.amount,
    required this.format,
    this.fullFormat,
    this.countUp = false,
    this.struck = false,
    this.date,
    this.dateFormat = 'dd MMM yyyy',
    this.timeLabel,
  });

  static const double _strikeThickness = UISpace.space0 + UISpace.hairline;

  @override
  Widget build(BuildContext context) {
    const onDark = AppColors.fgInverse;
    final placedAt = date;
    final time = placedAt == null ? '' : DateTimeHelper.toLocalDateTime(date: placedAt, format: 'h:mm a');
    final wordTime = timeLabel;
    final full = fullFormat;
    final soft = onDark.withValues(alpha: 0.85);
    // The display style has no struck-through variant, so the figure is a raw Text on it.
    final style = Theme.of(context).textTheme.displayLarge?.copyWith(
      color: onDark,
      decoration: struck ? TextDecoration.lineThrough : null,
      decorationColor: onDark,
      decorationThickness: _strikeThickness,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Opacity(
            opacity: struck ? 0.6 : 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Overline(label, color: AppColors.brand100),
                const SizedBox(height: UISpace.space0),
                // Outside the FittedBox, so the bubble keeps its own size however far the figure
                // is scaled down to fit.
                DashboardAmountTooltip(
                  value: amount,
                  format: full ?? format,
                  label: label,
                  enabled: full != null && full(amount) != format(amount),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: countUp
                        ? DashboardCountUp(
                            value: amount,
                            format: format,
                            builder: (text) => Text(text, maxLines: 1, style: style),
                          )
                        : Text(format(amount), maxLines: 1, style: style),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (placedAt != null) ...[
          const SizedBox(width: UISpace.space3),
          Padding(
            padding: const EdgeInsets.only(bottom: UISpace.space1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AssetSvgWidget(
                      url: AssetIcons.calendar,
                      width: UISpace.iconXs,
                      height: UISpace.iconXs,
                      color: soft,
                    ),
                    const SizedBox(width: UISpace.space1Half),
                    Caption(
                      DateTimeHelper.toLocalDateTime(date: placedAt, format: dateFormat),
                      color: soft,
                    ),
                  ],
                ),
                const SizedBox(height: UISpace.space0),
                Caption(wordTime == null ? time : wordTime(time), color: soft),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
