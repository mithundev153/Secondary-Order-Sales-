import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/presentation/smart/texts/headline.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A dashboard card's title, with a muted [trailing] note on the same baseline, e.g.
/// "Stock health · ৳ 38.6 L on hand".
class DashboardCardTitle extends StatelessWidget {
  final String title;
  final String? trailing;

  /// Lets a long [trailing] wrap, right-aligned, beside a short title, instead of the title
  /// giving way to it.
  final bool trailingWraps;

  const DashboardCardTitle(this.title, {super.key, this.trailing, this.trailingWraps = false});

  @override
  Widget build(BuildContext context) {
    final note = trailing;

    if (trailingWraps) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          TitleSmall(title, maxLines: 1),
          if (note != null) ...[
            const SizedBox(width: UISpace.space2),
            Expanded(
              child: Caption(note, color: AppColors.fgMuted, align: TextAlign.right),
            ),
          ],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: TitleSmall(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        if (note != null) ...[
          const SizedBox(width: UISpace.space2),
          Caption(note, color: AppColors.fgMuted),
        ],
      ],
    );
  }
}
