import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/core/presentation/smart/smart_depth.dart';

enum AppBadgeVariant {
  solid,
  outlined,
}

class AppBadgeWidget extends StatelessWidget {
  final String? text;
  final Color backgroundColor;
  final Color textColor;
  final Color borderColor;
  final double radius;
  final AppBadgeVariant variant;
  final bool isSmall;

  final IconData? prefixIcon;
  final IconData? suffixIcon;

  const AppBadgeWidget({
    super.key,
    required this.text,
    this.backgroundColor = AppColors.fgMuted,
    this.textColor = AppColors.fgInverse,
    this.borderColor = AppColors.borderStrong,
    this.radius = UIRadius.radiusSm,
    this.variant = AppBadgeVariant.solid,
    this.isSmall = false,
    this.prefixIcon,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    final iconSize = isSmall ? UISpace.space3 : UISpace.iconXs;

    return Smart3DBox(
      radius: BorderRadius.circular(radius),
      depth: SmartDepth.low,
      lipColor: Smart3D.darken(backgroundColor, 0.08),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isSmall ? UISpace.space2 : UISpace.paddingS,
          vertical: isSmall ? UISpace.space1 : 6,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(radius),
          border: variant == AppBadgeVariant.outlined ? Border.all(color: borderColor) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (prefixIcon != null) ...[
              Icon(
                prefixIcon,
                size: iconSize,
                color: textColor,
              ),
              const SizedBox(width: UISpace.space1),
            ],
  
            // Flexible + ellipsis: a long label (e.g. a status name in a narrow
            // column) shortens instead of overflowing the row.
            Flexible(
              child: isSmall
                  ? CaptionSmall(
                      text,
                      color: textColor,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  : Caption(
                      text,
                      color: textColor,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
  
            if (suffixIcon != null) ...[
              const SizedBox(width: UISpace.space1),
              Icon(
                suffixIcon,
                size: iconSize,
                color: textColor,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
