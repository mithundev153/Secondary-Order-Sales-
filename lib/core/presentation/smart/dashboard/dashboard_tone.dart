import 'package:flutter/material.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';

/// An accent colour and the shades the v2 dashboard derives from it, following the design:
/// an opaque [soft] tint for tile and pill fills, a darker [ink] for text on that tint, a
/// [solid] fill for selected tiles, and a translucent [orb] for decoration.
class DashboardTone {
  final Color strong;
  final Color? _ink;
  final Color? _soft;
  final bool _inkFill;
  final double _orbOpacity;

  const DashboardTone(this.strong, {Color? ink, Color? soft, bool inkFill = false, double orbOpacity = 0.1})
    : _ink = ink,
      _soft = soft,
      _inkFill = inkFill,
      _orbOpacity = orbOpacity;

  /// Text colour on [soft]: the accent darkened, as the design's inks are (e.g. teal
  /// #1EA7A4 → #12706E), so labels stay readable on the pale tint.
  Color get ink => _ink ?? _darken(strong);

  Color get soft => _soft ?? Color.alphaBlend(strong.withValues(alpha: 0.1), AppColors.bgDefault);

  /// Fill for a selected tile. Accents too light to carry white text fill with [ink] instead.
  Color get solid => _inkFill ? ink : strong;

  Color get orb => strong.withValues(alpha: _orbOpacity);

  // The design's inks sit at about two-thirds of their accent's lightness.
  static const double _inkLightness = 0.68;

  static Color _darken(Color color) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness(hsl.lightness * _inkLightness).toColor();
  }

  static const brand = DashboardTone(
    AppColors.primary,
    ink: AppColors.brand700,
    soft: AppColors.brand50,
    orbOpacity: 0.08,
  );
  static const success = DashboardTone(AppColors.success, ink: AppColors.success700, soft: AppColors.success50);
  static const warning = DashboardTone(AppColors.warning, ink: AppColors.warning700, soft: AppColors.warning50);
  static const danger = DashboardTone(AppColors.danger, ink: AppColors.danger700, soft: AppColors.danger50);
  static const info = DashboardTone(AppColors.info, ink: AppColors.info700, soft: AppColors.info50);
  static const teal = DashboardTone(AppColors.teal, ink: AppColors.teal700, soft: AppColors.teal50, inkFill: true);

  static const magenta = DashboardTone(
    AppColors.magenta500,
    ink: AppColors.magenta700,
    soft: AppColors.magenta50,
    orbOpacity: 0.08,
  );
  static const returns = DashboardTone(
    AppColors.goodsReturn,
    ink: AppColors.warning700,
    soft: AppColors.warning50,
    inkFill: true,
  );

  static const List<DashboardTone> _palette = [brand, success, warning, danger, info, teal, magenta, returns];

  /// The tone of an accent sent from outside the app, e.g. by the API. A design accent gets its
  /// hand-picked shades; any other is derived, and fills a selected tile with [ink] when it is
  /// too light to carry white text.
  static DashboardTone fromColor(Color color) {
    for (final tone in _palette) {
      if (tone.strong.toARGB32() == color.toARGB32()) return tone;
    }
    return DashboardTone(color, inkFill: ThemeData.estimateBrightnessForColor(color) == Brightness.light);
  }

  /// Green at 80%+, amber at 60%+, red below.
  static DashboardTone forRatio(double percent) {
    if (percent >= 80) return success;
    if (percent >= 60) return warning;
    return danger;
  }
}
