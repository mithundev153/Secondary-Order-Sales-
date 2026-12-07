import 'package:flutter/widgets.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A small rounded square of a series colour, as used in legends, optionally with its [label].
class DashboardSwatch extends StatelessWidget {
  final Color color;
  final String? label;
  final double size;
  final Color labelColor;

  const DashboardSwatch({
    super.key,
    required this.color,
    this.label,
    this.size = UISpace.space2Half,
    this.labelColor = AppColors.fgSoft,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, borderRadius: UIRadius.xsPlus),
    );
    final text = label;
    if (text == null) return box;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        box,
        const SizedBox(width: UISpace.space1Half),
        Flexible(
          child: Caption(text, color: labelColor, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
