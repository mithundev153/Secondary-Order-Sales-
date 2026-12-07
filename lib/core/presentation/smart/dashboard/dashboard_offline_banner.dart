import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/asset_icons.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// The amber notice a [DashboardHeader] shows under its profile row while offline, e.g.
/// "You're offline. Showing data saved at 9:14 AM."
class DashboardOfflineBanner extends StatelessWidget {
  final String text;

  const DashboardOfflineBanner({super.key, required this.text});

  static const double height = UISpace.space10;
  static const double _iconSize = UISpace.space4 + UISpace.space0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: UISpace.space3),
        decoration: const BoxDecoration(color: AppColors.warning50, borderRadius: UIRadius.lgPlus),
        child: Row(
          children: [
            const AssetSvgWidget(
              url: AssetIcons.wifiOff,
              width: _iconSize,
              height: _iconSize,
              color: AppColors.warning700,
            ),
            const SizedBox(width: UISpace.space2Half),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: LabelBold(text, color: AppColors.warning700, maxLines: 1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
