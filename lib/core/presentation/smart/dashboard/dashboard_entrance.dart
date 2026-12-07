import 'package:flutter/widgets.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_motion.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// Fades its child in while lifting it into place, staggered by [index] so a group of cards
/// arrives as a cascade.
class DashboardEntrance extends StatelessWidget {
  final int index;
  final Widget child;

  const DashboardEntrance({super.key, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    final delay = DashboardMotion.staggerFor(index);
    final duration = DashboardMotion.of(context, DashboardMotion.entrance, delay: delay);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: DashboardMotion.delayed(delay, duration),
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * UISpace.space6), child: child),
      ),
    );
  }
}
