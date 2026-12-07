import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_motion.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A horizontal bar that fills from empty to [fraction] when it first shows, and resizes
/// smoothly when the value changes.
class DashboardAnimatedBar extends StatelessWidget {
  /// Filled share of the track, 0–1.
  final double fraction;
  final Color color;
  final Color trackColor;
  final double height;
  final BorderRadius borderRadius;

  /// Width the fill never goes below, even at zero, so every row keeps a visible stub.
  final double minWidth;
  final Duration delay;

  const DashboardAnimatedBar({
    super.key,
    required this.fraction,
    required this.color,
    required this.trackColor,
    required this.height,
    this.borderRadius = UIRadius.sm,
    this.minWidth = 0,
    this.delay = Duration.zero,
  });

  @override
  Widget build(BuildContext context) {
    final duration = DashboardMotion.of(context, DashboardMotion.fill, delay: delay);
    final target = fraction.isFinite ? fraction.clamp(0.0, 1.0) : 0.0;

    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        height: height,
        color: trackColor,
        alignment: Alignment.centerLeft,
        child: LayoutBuilder(
          builder: (context, constraints) => TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: target),
            duration: duration,
            curve: DashboardMotion.delayed(delay, duration),
            builder: (context, value, _) => Container(
              width: max(min(minWidth, constraints.maxWidth), constraints.maxWidth * value),
              decoration: BoxDecoration(color: color, borderRadius: borderRadius),
            ),
          ),
        ),
      ),
    );
  }
}
