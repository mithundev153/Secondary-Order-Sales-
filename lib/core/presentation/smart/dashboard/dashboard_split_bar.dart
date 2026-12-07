import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_motion.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// One part of a [DashboardSplitBar].
class DashboardSplitSegment {
  final double value;
  final Color color;

  const DashboardSplitSegment(this.value, this.color);
}

/// A bar split into coloured parts in proportion to their values, with a hairline gap between
/// them; only the outer ends are rounded. The parts grow out from the left when it first shows.
class DashboardSplitBar extends StatelessWidget {
  final List<DashboardSplitSegment> segments;
  final double height;

  /// Width no part goes below, so a small share stays visible.
  final double minSegment;
  final String? semanticLabel;
  final Duration delay;

  const DashboardSplitBar({
    super.key,
    required this.segments,
    this.height = UISpace.space3,
    this.minSegment = UISpace.space1,
    this.semanticLabel,
    this.delay = Duration.zero,
  });

  static const double _gap = UISpace.space0;
  static const Radius _radius = Radius.circular(UIRadius.radiusXs);

  @override
  Widget build(BuildContext context) {
    final parts = segments.where((s) => s.value > 0).toList();
    final total = parts.fold(0.0, (sum, s) => sum + s.value);
    final duration = DashboardMotion.of(context, DashboardMotion.fill, delay: delay);

    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final available = max(0.0, constraints.maxWidth - _gap * max(0, parts.length - 1));
              final widths = [for (final s in parts) max(minSegment, total > 0 ? s.value / total * available : 0)];
              // Shrink the parts above the minimum so the stubs still fit.
              final overflow = widths.fold(0.0, (sum, w) => sum + w) - available;
              if (overflow > 0) {
                final shrinkable = widths.where((w) => w > minSegment).fold(0.0, (sum, w) => sum + w);
                for (var i = 0; i < widths.length; i++) {
                  if (widths[i] > minSegment && shrinkable > 0) widths[i] -= overflow * widths[i] / shrinkable;
                }
              }

              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: duration,
                curve: DashboardMotion.delayed(delay, duration),
                builder: (context, t, _) => Row(
                  children: [
                    for (var i = 0; i < parts.length; i++) ...[
                      if (i > 0) SizedBox(width: _gap * t),
                      Container(
                        width: widths[i] * t,
                        height: height,
                        decoration: BoxDecoration(
                          color: parts[i].color,
                          borderRadius: BorderRadius.horizontal(
                            left: i == 0 ? _radius : Radius.zero,
                            right: i == parts.length - 1 ? _radius : Radius.zero,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
