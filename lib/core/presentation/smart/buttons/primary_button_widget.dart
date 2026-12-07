import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/button_token.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/core/presentation/smart/smart_depth.dart';

class PrimaryButtonWidget extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;

  final bool isLoading;
  final bool enabled;

  final Widget? prefixIcon;
  final Widget? suffixIcon;

  final ButtonSize size;

  final double? width;
  final Color? backgroundColor;

  const PrimaryButtonWidget({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.enabled = true,
    this.prefixIcon,
    this.suffixIcon,
    this.size = ButtonSize.xl,
    this.width,
    this.backgroundColor,
  });

  bool get _isDisabled => !enabled || onPressed == null;

  @override
  Widget build(BuildContext context) {
    return Smart3DBox(
      radius: UIRadius.md,
      depth: _isDisabled || isLoading ? SmartDepth.flat : SmartDepth.mid,
      lipColor: Smart3D.darken(backgroundColor ?? AppColors.primary, 0.14),
      shadowTint: backgroundColor ?? AppColors.primary,
      pressable: true,
      child: SizedBox(
        width: width,
        height: size.height,
        child: ElevatedButton(
          onPressed: _isDisabled || isLoading ? null : onPressed,
  
          style: ButtonStyle(
            /// ====================================================
            /// ELEVATION
            /// ====================================================
            elevation: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.pressed)) {
                return 0;
              }
  
              return 2;
            }),
  
            shadowColor: WidgetStateProperty.all(
              Colors.black.withValues(alpha: 0.12),
            ),
  
            /// ====================================================
            /// BACKGROUND COLORS
            /// ====================================================
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return backgroundColor != null ? backgroundColor!.withValues(alpha: 0.4) : AppColors.disabledPrimary;
              }
  
              if (states.contains(WidgetState.pressed)) {
                return backgroundColor != null ? backgroundColor!.withValues(alpha: 0.8) : AppColors.bgInverse;
              }
  
              if (states.contains(WidgetState.hovered)) {
                return backgroundColor != null ? backgroundColor!.withValues(alpha: 0.9) : AppColors.buttonHover;
              }
  
              return backgroundColor ?? AppColors.primary;
            }),
  
            /// ====================================================
            /// FOREGROUND
            /// ====================================================
            foregroundColor: WidgetStateProperty.all(AppColors.fgInverse),
  
            overlayColor: WidgetStateProperty.all(Colors.transparent),
  
            /// ====================================================
            /// PADDING
            /// ====================================================
            padding: WidgetStateProperty.all(
              EdgeInsets.symmetric(
                horizontal: size.horizontalPadding,
              ),
            ),
  
            /// ====================================================
            /// SIZE
            /// ====================================================
            minimumSize: WidgetStateProperty.all(
              Size(size.minWidth, size.height),
            ),
  
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  
            /// ====================================================
            /// SHAPE
            /// ====================================================
            shape: WidgetStateProperty.all(
              RoundedRectangleBorder(
                borderRadius: UIRadius.md,
              ),
            ),
          ),
  
          /// ======================================================
          /// CHILD
          /// ======================================================
          child: isLoading
              ? SizedBox(
                  width: size.loaderSize,
                  height: size.loaderSize,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.fgInverse,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    /// ==============================================
                    /// PREFIX ICON
                    /// ==============================================
                    if (prefixIcon != null) ...[
                      IconTheme(
                        data: IconThemeData(
                          size: size.iconSize,
                          color: AppColors.fgInverse,
                        ),
                        child: prefixIcon!,
                      ),
  
                      SizedBox(width: size.iconGap),
                    ],
  
                    /// ==============================================
                    /// TEXT
                    /// ==============================================
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Label(
                          text,
                          color: AppColors.fgInverse,
                          maxLines: 1,
                        ),
                      ),
                    ),
  
                    /// ==============================================
                    /// SUFFIX ICON
                    /// ==============================================
                    if (suffixIcon != null) ...[
                      SizedBox(width: size.iconGap),
  
                      IconTheme(
                        data: IconThemeData(
                          size: size.iconSize,
                          color: AppColors.fgInverse,
                        ),
                        child: suffixIcon!,
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
