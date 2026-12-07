import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tone.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// Small status pill on the tone's soft fill: a leading dot, or an [icon] (an SVG asset), and a
/// short label. The [dense] pill is the slimmer one that sits under a figure.
class DashboardPill extends StatelessWidget {
  final String text;
  final DashboardTone tone;
  final String? icon;
  final bool dense;

  const DashboardPill({
    super.key,
    required this.text,
    required this.tone,
    this.icon,
    this.dense = false,
  });

  static const double _height = UISpace.space6 + UISpace.space0;
  static const double _denseHeight = UISpace.space6;
  static const double _dotSize = UISpace.space1Half;

  @override
  Widget build(BuildContext context) {
    final iconAsset = icon;

    return Container(
      height: dense ? _denseHeight : _height,
      padding: EdgeInsets.symmetric(horizontal: dense ? UISpace.space2 : UISpace.space2Half),
      decoration: BoxDecoration(color: tone.soft, borderRadius: UIRadius.pill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (iconAsset != null) ...[
            AssetSvgWidget(url: iconAsset, width: UISpace.iconXs, height: UISpace.iconXs, color: tone.ink),
            const SizedBox(width: UISpace.space1),
          ] else ...[
            Container(
              width: _dotSize,
              height: _dotSize,
              decoration: BoxDecoration(color: tone.strong, shape: BoxShape.circle),
            ),
            const SizedBox(width: UISpace.space1Half),
          ],
          Flexible(
            child: CaptionBold(text, color: tone.ink, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
