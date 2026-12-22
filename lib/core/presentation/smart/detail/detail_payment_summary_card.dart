import 'package:flutter/material.dart';
import 'package:gbserp/core/presentation/smart/detail/count_up_text.dart';
import 'package:gbserp/core/presentation/smart/dashboard/dashboard_divider.dart';
import 'package:gbserp/core/presentation/smart/dashboard/dashboard_section_card.dart';
import 'package:gbserp/core/presentation/smart/detail/detail_amount_tap.dart';
import 'package:gbserp/core/presentation/smart/texts/bodys.dart';
import 'package:gbserp/core/presentation/smart/texts/headline.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// An order's money from the items subtotal down to what is owed: the [rows] — discounts, free
/// goods, tax, rounding — a rule, then the [total] in large type, and an optional [note] under it.
///
/// The figures are the caller's to work out; this only lays them out.
class DetailPaymentSummaryCard extends StatelessWidget {
  /// Null reads "Payment summary".
  final String? title;
  final String? trailingText;
  final List<DetailSummaryRow> rows;
  final String totalLabel;
  final String total;

  /// The [total] as a number, with [fullFormat]: a tap on a total written short (৳ 2.21 L) then
  /// shows it in full. Either null leaves the total as it is.
  final double? totalAmount;
  final String Function(double amount)? fullFormat;

  /// Under the total, e.g. a `DetailOfferNote` of what the offers are worth.
  final Widget? note;

  const DetailPaymentSummaryCard({
    super.key,
    this.title,
    this.trailingText,
    required this.rows,
    required this.totalLabel,
    required this.total,
    this.totalAmount,
    this.fullFormat,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final below = note;

    return DashboardSectionCard(
      title: title ?? l.orderDetailPaymentSummary,
      trailingText: trailingText,
      spacing: UISpace.space2Half,
      children: [
        ...rows,
        const DashboardDivider(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            LabelBold(totalLabel, color: AppColors.fgDefault),
            const SizedBox(width: UISpace.space3),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                // Outside the FittedBox, so the bubble keeps its size however far the total shrinks.
                child: DetailAmountTap(
                  amount: totalAmount,
                  fullFormat: fullFormat,
                  shown: total,
                  label: totalLabel,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: CountUpText(total, builder: (t) => HeadlineSmall(t, color: AppColors.fgDefault, maxLines: 1)),
                  ),
                ),
              ),
            ),
          ],
        ),
        ?below,
      ],
    );
  }
}

/// A [DetailPaymentSummaryCard] row: a label with an optional muted note after it, and the figure
/// at the end. Pass [AppColors.success700] as [valueColor] for what comes off the order.
class DetailSummaryRow extends StatelessWidget {
  final String label;
  final String? note;
  final String value;

  /// The [value] as a number, with [fullFormat]: a tap on a figure written short (৳ 2.21 L) then
  /// shows it in full. Either null leaves the figure as it is.
  final double? amount;
  final String Function(double amount)? fullFormat;
  final Color valueColor;

  const DetailSummaryRow({
    super.key,
    required this.label,
    this.note,
    required this.value,
    this.amount,
    this.fullFormat,
    this.valueColor = AppColors.fgDefault,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final noteText = note;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              text: label,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.fgSoft),
              children: [
                if (noteText != null)
                  TextSpan(
                    text: ' $noteText',
                    style: textTheme.labelSmall?.copyWith(color: AppColors.fgMuted),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: UISpace.space3),
        DetailAmountTap(
          amount: amount,
          fullFormat: fullFormat,
          shown: value,
          label: label,
          child: CountUpText(value, builder: (t) => LabelBold(t, color: valueColor, maxLines: 1)),
        ),
      ],
    );
  }
}
