import 'package:flutter/material.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/theme/app_shadows.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/core/presentation/smart/smart_depth.dart';

class AppCardWidget extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final bool hasBorder;
  final Color? borderColor;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final List<BoxShadow>? boxShadow;

  const AppCardWidget({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius,
    this.hasBorder = false,
    this.borderColor,
    this.onTap,
    this.backgroundColor,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    return Smart3DBox(
      radius: borderRadius ?? UIRadius.md,
      sheen: false,
      pressable: onTap != null,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: padding ?? const EdgeInsets.all(UISpace.paddingM),
          decoration: BoxDecoration(
            color: backgroundColor ?? AppColors.bgDefault,
            borderRadius: borderRadius ?? UIRadius.md,
            boxShadow: boxShadow ?? AppShadows.xs,
            border: hasBorder ? Border.all(color: borderColor ?? AppColors.borderDefault) : null,
          ),
          child: child,
        ),
      ),
    );
  }
}
