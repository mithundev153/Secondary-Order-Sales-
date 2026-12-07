import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/asset_icons.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A line's product photo, or a neutral box while the API sends none. A free gift wears a gift
/// badge on its corner.
class DetailProductThumb extends StatelessWidget {
  final String? imageUrl;
  final bool free;

  const DetailProductThumb({super.key, this.imageUrl, this.free = false});

  static const double size = UISpace.space12 + UISpace.space1;
  static const double _badgeSize = UISpace.space5 + UISpace.space0;
  static const double _badgeBorder = UISpace.space0;

  @override
  Widget build(BuildContext context) {
    const placeholder = Center(
      child: AssetSvgWidget(
        url: AssetIcons.package,
        width: UISpace.space6,
        height: UISpace.space6,
        color: AppColors.fgFaint,
      ),
    );
    final url = imageUrl?.trim() ?? '';

    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: UIRadius.lgPlus,
              border: Border.all(color: free ? AppColors.warning100 : AppColors.borderDefault),
            ),
            child: url.isEmpty
                ? placeholder
                : Image.network(url, fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder),
          ),
          if (free)
            Positioned(
              right: -UISpace.space1Half,
              top: -UISpace.space1Half,
              child: Container(
                width: _badgeSize,
                height: _badgeSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.warning,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.bgDefault, width: _badgeBorder),
                ),
                child: const AssetSvgWidget(
                  url: AssetIcons.gift,
                  width: UISpace.space3,
                  height: UISpace.space3,
                  color: AppColors.fgInverse,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
