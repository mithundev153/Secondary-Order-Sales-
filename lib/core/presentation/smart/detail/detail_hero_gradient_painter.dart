import 'dart:math';

import 'package:flutter/material.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';

/// The gradient behind a v2 detail page's header: a 165° sweep from the darkest brand blue to the
/// primary, lit by a soft blue glow from the top-right and a fainter [lowerGlow] from the
/// bottom-left — the designs' three layered CSS gradients. Orders glow teal, returns orange.
class DetailHeroGradientPainter extends CustomPainter {
  final Color lowerGlow;
  final double lowerGlowOpacity;
  final List<Color> _sweep;
  final List<double> _sweepStops;
  final double _sweepDegrees;

  const DetailHeroGradientPainter({this.lowerGlow = AppColors.teal, this.lowerGlowOpacity = 0.25})
    : _sweep = const [AppColors.brand900, AppColors.bgInverse, AppColors.brand500],
      _sweepStops = const [0, 0.5, 1],
      _sweepDegrees = 165;

  /// The danger red leading into the brand blue, as on the sign-in header after an error
  /// (`DashboardHeaderGradient.danger`), for a page flagging something wrong.
  const DetailHeroGradientPainter.danger()
    : lowerGlow = AppColors.danger,
      lowerGlowOpacity = 0,
      _sweep = const [AppColors.danger700, AppColors.danger, AppColors.brand500],
      _sweepStops = const [0, 0.45, 1],
      _sweepDegrees = 140;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final (begin, end) = _cssLine(_sweepDegrees, size);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: begin,
          end: end,
          colors: _sweep,
          stops: _sweepStops,
        ).createShader(rect),
    );

    canvas
      ..save()
      ..clipRect(rect);
    _glow(
      canvas,
      center: rect.topRight,
      radii: Size(size.width * 1.1, size.height * 0.7),
      color: AppColors.secondary.withValues(alpha: 0.6),
      reach: 0.6,
    );
    _glow(
      canvas,
      center: rect.bottomLeft,
      radii: Size(size.width * 0.8, size.height * 0.6),
      color: lowerGlow.withValues(alpha: lowerGlowOpacity),
      reach: 0.65,
    );
    canvas.restore();
  }

  /// An elliptical glow fading from [color] at [center] to clear at [reach] of [radii] — CSS's
  /// `radial-gradient(<rx> <ry> at <center>, <color> 0%, transparent <reach>)`.
  static void _glow(
    Canvas canvas, {
    required Offset center,
    required Size radii,
    required Color color,
    required double reach,
  }) {
    if (radii.isEmpty) return;
    const unit = Rect.fromLTRB(-1, -1, 1, 1);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(radii.width, radii.height)
      ..drawOval(
        unit,
        Paint()
          ..shader = RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
            stops: [0, reach],
          ).createShader(unit),
      )
      ..restore();
  }

  /// Begin and end of a CSS `linear-gradient(<degrees>deg)` over a box of [size]: the line runs
  /// through the centre at that angle (0° = up, clockwise) and is long enough for the far corners
  /// to reach its ends.
  static (Alignment, Alignment) _cssLine(double degrees, Size size) {
    final radians = degrees * pi / 180;
    final dx = sin(radians);
    final dy = -cos(radians);
    final length = (size.width * dx).abs() + (size.height * dy).abs();
    final x = size.width > 0 ? dx * length / size.width : 0.0;
    final y = size.height > 0 ? dy * length / size.height : 0.0;
    return (Alignment(-x, -y), Alignment(x, y));
  }

  @override
  bool shouldRepaint(DetailHeroGradientPainter oldDelegate) =>
      oldDelegate.lowerGlow != lowerGlow ||
      oldDelegate.lowerGlowOpacity != lowerGlowOpacity ||
      oldDelegate._sweepDegrees != _sweepDegrees;
}
