import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/core/presentation/smart/smart_depth.dart';

/// A small figure in a grey (or tinted) panel: a label, the [value] widget, and a caption.
class DashboardMiniStat extends StatelessWidget {
  final String label;
  final Widget value;
  final String? caption;
  final Color background;
  final Color labelColor;
  final Color captionColor;

  /// Overline labels for the hero card's stats; captions elsewhere.
  final bool overlineLabel;

  const DashboardMiniStat({
    super.key,
    required this.label,
    required this.value,
    this.caption,
    this.background = AppColors.bg,
    this.labelColor = AppColors.fgMuted,
    this.captionColor = AppColors.fgMuted,
    this.overlineLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    final cap = caption;
    return Smart3DBox(
      radius: UIRadius.lgPlus,
      depth: SmartDepth.low,
      lipColor: Smart3D.darken(background, 0.05),
      child: Container(
        padding: const EdgeInsets.all(UISpace.space2Half),
        decoration: BoxDecoration(color: background, borderRadius: UIRadius.lgPlus),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Like the value, a label too wide for a narrow panel shrinks to fit rather than being
            // cut short.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: overlineLabel
                  ? Overline(label.toUpperCase(), color: labelColor, maxLines: 1)
                  : Caption(label, color: labelColor, maxLines: 1),
            ),
            const SizedBox(height: UISpace.space0),
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: value),
            if (cap != null) ...[
              const SizedBox(height: UISpace.space0),
              Caption(cap, color: captionColor),
            ],
          ],
        ),
      ),
    );
  }
}
