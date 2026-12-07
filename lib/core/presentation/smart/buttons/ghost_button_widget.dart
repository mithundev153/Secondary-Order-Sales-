import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/button_token.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

class GhostButtonWidget extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;

  final bool isLoading;
  final bool enabled;

  final Widget? prefixIcon;
  final Widget? suffixIcon;

  final ButtonSize size;

  final double? width;
  final Color? buttonColor;

  const GhostButtonWidget({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.enabled = true,
    this.prefixIcon,
    this.suffixIcon,
    this.size = ButtonSize.xl,
    this.width,
    this.buttonColor,
  });

  bool get _isDisabled => !enabled || onPressed == null;

  Color get _effectiveForegroundColor {
    if (_isDisabled) {
      return buttonColor != null ? buttonColor!.withValues(alpha: 0.4) : AppColors.disabledPrimary;
    }

    return buttonColor ?? AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: size.height,
      child: TextButton(
        onPressed: _isDisabled || isLoading ? null : onPressed,

        style: ButtonStyle(
          /// ====================================================
          /// ELEVATION
          /// ====================================================
          elevation: WidgetStateProperty.all(0),

          overlayColor: WidgetStateProperty.all(
            Colors.transparent,
          ),

          /// ====================================================
          /// BACKGROUND COLORS
          /// ====================================================
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return Colors.transparent;
            }

            if (states.contains(WidgetState.pressed)) {
              return buttonColor != null ? buttonColor!.withValues(alpha: 0.10) : AppColors.brand100;
            }

            if (states.contains(WidgetState.hovered)) {
              return buttonColor != null ? buttonColor!.withValues(alpha: 0.05) : AppColors.brand50;
            }

            return Colors.transparent;
          }),

          /// ====================================================
          /// FOREGROUND
          /// ====================================================
          foregroundColor: WidgetStateProperty.all(
            _effectiveForegroundColor,
          ),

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
                  color: _effectiveForegroundColor,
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
                        color: _effectiveForegroundColor,
                      ),
                      child: prefixIcon!,
                    ),
                    SizedBox(width: size.iconGap),
                  ],

                  /// ==============================================
                  /// TEXT
                  /// ==============================================
                  Label(
                    text,
                    color: _effectiveForegroundColor,
                  ),

                  /// ==============================================
                  /// SUFFIX ICON
                  /// ==============================================
                  if (suffixIcon != null) ...[
                    SizedBox(width: size.iconGap),
                    IconTheme(
                      data: IconThemeData(
                        size: size.iconSize,
                        color: _effectiveForegroundColor,
                      ),
                      child: suffixIcon!,
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
