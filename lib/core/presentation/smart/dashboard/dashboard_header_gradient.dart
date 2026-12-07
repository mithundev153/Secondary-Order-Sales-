import 'dart:math';

import 'package:flutter/material.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';

/// The header's two layered gradients: a 140° brand sweep, lit from the top-right by an
/// elliptical glow 120% as wide and 90% as tall as the header.
class DashboardHeaderGradient extends StatelessWidget {
  /// Painted over the gradient and under the header's content, e.g. a [BrandWatermark].
  final Widget? watermark;

  final List<Color> _sweep;
  final List<double> _sweepStops;
  final Color _glow;
  final double _glowAlpha;

  const DashboardHeaderGradient({super.key, this.watermark})
    : _sweep = const [AppColors.bgInverse, AppColors.brand600, AppColors.brand500],
      _sweepStops = const [0, 0.52, 1],
      _glow = AppColors.secondary,
      _glowAlpha = 0.45;

  /// The same sweep and glow with the danger red leading into the brand blue, for a header
  /// flagging an error, such as rejected sign-in credentials.
  const DashboardHeaderGradient.danger({super.key, this.watermark})
    : _sweep = const [AppColors.danger700, AppColors.danger, AppColors.brand500],
      _sweepStops = const [0, 0.45, 1],
      _glow = AppColors.secondary,
      _glowAlpha = 0.45;

  static const double _sweepDegrees = 140;
  static const double _glowWidth = 1.2;
  static const double _glowHeight = 0.9;

  /// Begin and end of a CSS `linear-gradient(<degrees>deg)` over a box of [size]: the line
  /// runs through the centre at that angle (0° = up, clockwise) and is long enough for the
  /// corners to reach its ends.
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
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final (begin, end) = _cssLine(_sweepDegrees, size);
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: begin,
              end: end,
              colors: _sweep,
              stops: _sweepStops,
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topRight,
                radius: 0.5,
                colors: [
                  _glow.withValues(alpha: _glowAlpha),
                  _glow.withValues(alpha: 0),
                ],
                stops: const [0, 0.6],
                transform: const _EllipseTransform(widthFactor: _glowWidth, heightFactor: _glowHeight),
              ),
            ),
            child: watermark ?? const SizedBox.expand(),
          ),
        );
      },
    );
  }
}

/// Stretches a top-right [RadialGradient] of radius 0.5 into an ellipse whose radii are
/// [widthFactor] × the box width and [heightFactor] × the box height, like CSS's
/// `radial-gradient(<w>% <h>% at 100% 0%)`.
class _EllipseTransform extends GradientTransform {
  final double widthFactor;
  final double heightFactor;

  const _EllipseTransform({required this.widthFactor, required this.heightFactor});

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    final radius = bounds.shortestSide * 0.5;
    if (radius <= 0) return null;
    final scaleX = bounds.width * widthFactor / radius;
    final scaleY = bounds.height * heightFactor / radius;
    final origin = bounds.topRight;
    return Matrix4.diagonal3Values(scaleX, scaleY, 1)
      ..setTranslationRaw(origin.dx - scaleX * origin.dx, origin.dy - scaleY * origin.dy, 0);
  }
}
