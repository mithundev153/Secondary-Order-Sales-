import 'package:flutter/widgets.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_motion.dart';

/// A number that counts up from 0 the first time it shows, and glides from its old value to the
/// new one when the value changes (e.g. switching period).
///
/// [format] turns the animated value into text; [builder] renders that text, so any of the
/// design-system text widgets can be used. Screen readers get the final value only.
class DashboardCountUp extends StatelessWidget {
  final double value;
  final String Function(double value) format;
  final Widget Function(String text) builder;
  final Duration delay;

  const DashboardCountUp({
    super.key,
    required this.value,
    required this.format,
    required this.builder,
    this.delay = Duration.zero,
  });

  @override
  Widget build(BuildContext context) {
    final duration = DashboardMotion.of(context, DashboardMotion.count, delay: delay);
    return Semantics(
      label: format(value),
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value),
          duration: duration,
          curve: DashboardMotion.delayed(delay, duration),
          builder: (context, current, _) => builder(format(current)),
        ),
      ),
    );
  }
}
