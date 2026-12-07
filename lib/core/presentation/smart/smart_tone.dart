import 'package:flutter/material.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';

/// The colour a smart widget speaks in: a strong colour for icons and fills, a soft one for tinted
/// backgrounds, and an ink that reads on the soft one.
enum SmartTone {
  brand(AppColors.primary, AppColors.brand50, AppColors.brand700),
  success(AppColors.success, AppColors.success50, AppColors.success700),
  warning(AppColors.warning, AppColors.warning50, AppColors.warning700),
  danger(AppColors.danger, AppColors.danger50, AppColors.danger700),
  info(AppColors.info, AppColors.info50, AppColors.info700),
  neutral(AppColors.fgMuted, AppColors.bgMuted, AppColors.fgDefault);

  const SmartTone(this.strong, this.soft, this.ink);

  final Color strong;
  final Color soft;
  final Color ink;
}

/// Shared timings, so every smart widget moves the same way.
abstract final class SmartMotion {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration normal = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 320);
  static const Curve curve = Curves.easeOutCubic;

  /// How far a pressed surface shrinks.
  static const double pressScale = 0.97;
}
