import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/asset_icons.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A green tag pill with what came off a line — "৳380.00", "5%" — for a `DetailPriceStrip` footer.
class DetailDiscountBadge extends StatelessWidget {
  final String text;

  const DetailDiscountBadge({super.key, required this.text});

  static const double _height = UISpace.space5;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _height,
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space2),
      decoration: const BoxDecoration(color: AppColors.success50, borderRadius: UIRadius.pill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AssetSvgWidget(
            url: AssetIcons.tag,
            width: UISpace.space3,
            height: UISpace.space3,
            color: AppColors.success700,
          ),
          const SizedBox(width: UISpace.space1),
          Flexible(
            child: CaptionBold(text, color: AppColors.success700, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
