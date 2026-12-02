import 'package:flutter/widgets.dart';

/// Timing for the v2 dashboard's motion, in one place so every card moves with the same rhythm.
/// Everything collapses to zero when the OS asks for reduced motion.
class DashboardMotion {
  DashboardMotion._();

  /// Numbers counting up to their value.
  static const Duration count = Duration(milliseconds: 1100);

  /// Rings and bars filling to their value.
  static const Duration fill = Duration(milliseconds: 1000);

  /// Cards fading and rising into place.
  static const Duration entrance = Duration(milliseconds: 520);

  /// Delay between consecutive items in a staggered group.
  static const Duration stagger = Duration(milliseconds: 70);

  /// A selection indicator sliding to a new option.
  static const Duration slide = Duration(milliseconds: 320);

  /// Small state changes: selection, expand/collapse, colour.
  static const Duration quick = Duration(milliseconds: 220);

  static const Curve emphasized = Curves.easeOutCubic;
  static const Curve standard = Curves.easeInOutCubic;

  static bool _reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [base] plus [delay], or zero when animations are disabled.
  static Duration of(BuildContext context, Duration base, {Duration delay = Duration.zero}) =>
      _reduced(context) ? Duration.zero : base + delay;

  /// A curve that waits out [delay] of a [total]-long animation before running [curve].
  static Curve delayed(Duration delay, Duration total, {Curve curve = emphasized}) {
    if (delay == Duration.zero || total == Duration.zero) return curve;
    final start = (delay.inMicroseconds / total.inMicroseconds).clamp(0.0, 1.0);
    return Interval(start, 1, curve: curve);
  }

  /// Stagger delay for the [index]th item, capped so long lists don't lag.
  static Duration staggerFor(int index, {int maxSteps = 4}) => stagger * index.clamp(0, maxSteps);
}
