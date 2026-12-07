import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/button_token.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tone.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/core/presentation/smart/smart_depth.dart';

/// ======================================================
/// SOFT BUTTON
/// ------------------------------------------------------
/// A tinted button: the [tone]'s soft fill with its ink for the label and
/// icons — the v2 detail pages' secondary actions, e.g. "Cancel return" on
/// [DashboardTone.danger] beside "Reset to draft" on [DashboardTone.brand].
///
/// Same API and sizes as the other app buttons, so it drops in where a
/// `SecondaryButtonWidget` or `GhostButtonWidget` was.
///
/// ```dart
/// Row(children: [
///   Expanded(child: SoftButtonWidget(
///     text: l.cancelReturn,
///     tone: DashboardTone.danger,
///     prefixIcon: const Icon(Icons.close_rounded),
///     onPressed: _cancel,
///   )),
///   const SizedBox(width: UISpace.space3),
///   Expanded(child: SoftButtonWidget(
///     text: l.resetToDraft,
///     prefixIcon: const Icon(Icons.restart_alt_rounded),
///     onPressed: _reset,
///   )),
/// ])
/// ```
/// ======================================================
class SoftButtonWidget extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool enabled;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final ButtonSize size;
  final double? width;

  /// Fill, label and icon colours. [DashboardTone.brand] by default.
  final DashboardTone tone;

  const SoftButtonWidget({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.enabled = true,
    this.prefixIcon,
    this.suffixIcon,
    this.size = ButtonSize.xl,
    this.width,
    this.tone = DashboardTone.brand,
  });

  bool get _isDisabled => !enabled || onPressed == null;

  @override
  Widget build(BuildContext context) {
    final disabled = _isDisabled;
    final ink = disabled ? AppColors.fgFaint : tone.ink;

    return Smart3DBox(
      radius: UIRadius.lg,
      depth: _isDisabled || isLoading ? SmartDepth.flat : SmartDepth.low,
      lipColor: Smart3D.darken(tone.soft, 0.08),
      pressable: true,
      child: SizedBox(
        width: width,
        height: size.height,
        child: TextButton(
          onPressed: disabled || isLoading ? null : onPressed,
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled) && !isLoading) return AppColors.bg;
              // Pressed and hovered darken the tint a step rather than flashing a ripple.
              if (states.contains(WidgetState.pressed)) {
                return Color.alphaBlend(tone.strong.withValues(alpha: 0.16), tone.soft);
              }
              if (states.contains(WidgetState.hovered)) {
                return Color.alphaBlend(tone.strong.withValues(alpha: 0.08), tone.soft);
              }
              return tone.soft;
            }),
            foregroundColor: WidgetStateProperty.all(ink),
            overlayColor: WidgetStateProperty.all(Colors.transparent),
            elevation: WidgetStateProperty.all(0),
            padding: WidgetStateProperty.all(EdgeInsets.symmetric(horizontal: size.horizontalPadding)),
            minimumSize: WidgetStateProperty.all(Size(size.minWidth, size.height)),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: WidgetStateProperty.all(const RoundedRectangleBorder(borderRadius: UIRadius.lg)),
          ),
          child: isLoading
              ? SizedBox.square(
                  dimension: size.loaderSize,
                  child: CircularProgressIndicator(strokeWidth: 2, color: tone.ink),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (prefixIcon != null) ...[
                      IconTheme(
                        data: IconThemeData(size: size.iconSize, color: ink),
                        child: prefixIcon!,
                      ),
                      SizedBox(width: size.iconGap),
                    ],
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: LabelBold(text, color: ink, maxLines: 1),
                      ),
                    ),
                    if (suffixIcon != null) ...[
                      SizedBox(width: size.iconGap),
                      IconTheme(
                        data: IconThemeData(size: size.iconSize, color: ink),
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
