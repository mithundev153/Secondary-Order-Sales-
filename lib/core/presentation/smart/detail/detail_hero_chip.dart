import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A status pill on a v2 detail header — "Not submitted", "Confirmed", "Partially received" — an
/// icon and a label in [ink] on [fill].
class DetailHeroChip extends StatelessWidget {
  final String label;
  final String icon;
  final Color fill;
  final Color ink;

  const DetailHeroChip({super.key, required this.label, required this.icon, required this.fill, required this.ink});

  static const double _height = UISpace.space6 + UISpace.space0;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _height,
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space2Half),
      decoration: BoxDecoration(color: fill, borderRadius: UIRadius.pill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AssetSvgWidget(url: icon, width: UISpace.iconXs, height: UISpace.iconXs, color: ink),
          const SizedBox(width: UISpace.space1),
          CaptionBold(label, color: ink, maxLines: 1),
        ],
      ),
    );
  }
}
