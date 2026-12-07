import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A round, translucent icon on the header gradient. Without [onTap] it is a status indicator.
class DashboardHeaderIcon extends StatelessWidget {
  final String icon;
  final String semanticLabel;
  final VoidCallback? onTap;

  const DashboardHeaderIcon({super.key, required this.icon, required this.semanticLabel, this.onTap});

  /// Size of the round buttons at the end of a header's profile row; the bell matches it.
  static const double size = UISpace.space10 + UISpace.space1;

  @override
  Widget build(BuildContext context) {
    const onDark = AppColors.fgInverse;
    final circle = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: onDark.withValues(alpha: 0.14), shape: BoxShape.circle),
      alignment: Alignment.center,
      child: AssetSvgWidget(url: icon, width: UISpace.iconS, height: UISpace.iconS, color: onDark),
    );

    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      child: onTap == null ? circle : GestureDetector(onTap: onTap, child: circle),
    );
  }
}
