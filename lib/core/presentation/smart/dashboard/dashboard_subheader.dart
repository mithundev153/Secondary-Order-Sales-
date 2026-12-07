import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// Heading of a block inside a dashboard card: a bold [title] and a muted [trailing] note on
/// the same baseline, e.g. "Expiry ladder · ৳ 7.20 L in 60 days".
class DashboardSubheader extends StatelessWidget {
  final String title;
  final String? trailing;

  const DashboardSubheader({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    final note = trailing;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(child: LabelBold(title, maxLines: 1, overflow: TextOverflow.ellipsis)),
        if (note != null) ...[
          const SizedBox(width: UISpace.space2),
          Caption(note, color: AppColors.fgMuted, maxLines: 1),
        ],
      ],
    );
  }
}
