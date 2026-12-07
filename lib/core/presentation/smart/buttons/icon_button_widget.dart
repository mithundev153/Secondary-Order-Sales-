import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/button_token.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/core/presentation/smart/smart_depth.dart';

class IconButtonWidget extends StatelessWidget {
  final VoidCallback? onPressed;

  final Widget icon;

  final bool enabled;
  final bool isLoading;

  final double size;
  final double iconSize;

  final AppIconButtonVariant variant;
  final AppIconButtonShape shape;

  /// ========================================================
  /// CUSTOM COLORS
  /// ========================================================
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;

  const IconButtonWidget({
    super.key,
    required this.icon,
    required this.onPressed,

    this.enabled = true,
    this.isLoading = false,

    this.size = UISpace.iconL,
    this.iconSize = UISpace.iconS,

    this.variant = AppIconButtonVariant.primary,
    this.shape = AppIconButtonShape.square,

    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
  });

  bool get _isDisabled => !enabled || onPressed == null;

  @override
  Widget build(BuildContext context) {
    /// ======================================================
    /// COLORS
    /// ======================================================
    final bool isPrimary = variant == AppIconButtonVariant.primary;

    final bool isSecondary = variant == AppIconButtonVariant.secondary;

    final bool isGhost = variant == AppIconButtonVariant.ghost;

    final Color resolvedBackgroundColor =
        backgroundColor ??
        (isPrimary
            ? AppColors.primary
            : isSecondary
            ? Colors.white
            : Colors.transparent);

    final Color resolvedForegroundColor = foregroundColor ?? (isPrimary ? Colors.white : AppColors.primary);

    final Color resolvedBorderColor = borderColor ?? (isSecondary || isGhost ? AppColors.steel300 : Colors.transparent);

    final BorderRadius borderRadius = shape == AppIconButtonShape.circle ? UIRadius.pill : UIRadius.md;

    return Smart3DBox(
      radius: shape == AppIconButtonShape.circle ? UIRadius.pill : UIRadius.md,
      depth: _isDisabled || isLoading || variant == AppIconButtonVariant.ghost ? SmartDepth.flat : SmartDepth.low,
      pressable: true,
      child: SizedBox(
        width: size,
        height: size,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _isDisabled || isLoading ? null : onPressed,
  
            borderRadius: borderRadius,
  
            hoverColor: isPrimary ? AppColors.brand600 : AppColors.brand50,
  
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
  
            child: Ink(
              decoration: BoxDecoration(
                color: _isDisabled ? AppColors.steel100 : resolvedBackgroundColor,
  
                borderRadius: borderRadius,
  
                border: Border.all(
                  color: _isDisabled ? AppColors.steel200 : resolvedBorderColor,
                ),
  
                // boxShadow: isPrimary ? UIShadows.sm : null,
              ),
  
              child: Center(
                child: isLoading
                    ? SizedBox(
                        width: iconSize,
                        height: iconSize,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _isDisabled ? AppColors.steel400 : resolvedForegroundColor,
                        ),
                      )
                    : IconTheme(
                        data: IconThemeData(
                          size: iconSize,
                          color: _isDisabled ? AppColors.steel400 : resolvedForegroundColor,
                        ),
                        child: icon,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
