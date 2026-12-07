import 'dart:math';
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_motion.dart';

class DashboardRingSegment {
  /// Share of the full circle, 0–1.
  final double fraction;
  final Color color;

  const DashboardRingSegment({required this.fraction, required this.color});
}

/// A ring chart: one progress arc (a single segment with rounded caps) or a donut of
/// consecutive segments separated by small gaps. [child] is centred inside the ring.
///
/// The arcs sweep in from empty the first time the ring shows and glide to new values when
/// they change.
class DashboardRing extends StatelessWidget {
  final double size;
  final double strokeWidth;
  final Color trackColor;
  final List<DashboardRingSegment> segments;
  final Widget? child;

  const DashboardRing({
    super.key,
    required this.size,
    required this.strokeWidth,
    required this.trackColor,
    required this.segments,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final fractions = [for (final s in segments) s.fraction.isFinite ? s.fraction.clamp(0.0, 1.0) : 0.0];

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<List<double>>(
        tween: _FractionsTween(begin: List.filled(fractions.length, 0.0), end: fractions),
        duration: DashboardMotion.of(context, DashboardMotion.fill),
        curve: DashboardMotion.emphasized,
        child: Center(child: child),
        builder: (context, animated, child) => CustomPaint(
          painter: _DashboardRingPainter(
            strokeWidth: strokeWidth,
            trackColor: trackColor,
            segments: [
              for (var i = 0; i < segments.length; i++)
                DashboardRingSegment(fraction: i < animated.length ? animated[i] : 0, color: segments[i].color),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Interpolates each segment's fraction; a segment missing on one side animates from/to 0.
class _FractionsTween extends Tween<List<double>> {
  _FractionsTween({super.begin, super.end});

  @override
  List<double> lerp(double t) {
    final from = begin ?? const <double>[];
    final to = end ?? const <double>[];
    return [
      for (var i = 0; i < to.length; i++) lerpDouble(i < from.length ? from[i] : 0.0, to[i], t) ?? to[i],
    ];
  }
}

class _DashboardRingPainter extends CustomPainter {
  final double strokeWidth;
  final Color trackColor;
  final List<DashboardRingSegment> segments;

  const _DashboardRingPainter({required this.strokeWidth, required this.trackColor, required this.segments});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    final isDonut = segments.length > 1;
    // Roughly 3px of circumference between donut segments.
    final gap = isDonut ? 3 / radius : 0.0;
    var start = -pi / 2;

    for (final segment in segments) {
      final sweep = 2 * pi * segment.fraction.clamp(0.0, 1.0);
      if (sweep <= 0) continue;
      final drawn = max(0.0, sweep - gap);
      if (drawn > 0) {
        canvas.drawArc(
          rect,
          start,
          drawn,
          false,
          Paint()
            ..color = segment.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth
            ..strokeCap = isDonut ? StrokeCap.butt : StrokeCap.round,
        );
      }
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DashboardRingPainter oldDelegate) => true;
}
