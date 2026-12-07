import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// Animates the [ShimmerBox]es below it: one soft diagonal glint that sweeps across the screen,
/// rests, and sweeps again.
///
/// Only the boxes shimmer. Cards, borders and tints around them paint as they are, so a skeleton
/// can sit inside the real card chrome. The glint is placed in screen coordinates on a shared
/// clock, so every box on screen — in this scope or in any other — catches the same light at
/// the same moment, however the skeleton is split up.
///
/// Wrap the skeleton once, then build it out of [ShimmerBox]es (or the `Skeleton*` blocks in this
/// folder, which already carry their own scope). Stops moving when the OS asks for reduced motion.
class ShimmerLoading extends StatefulWidget {
  final Widget child;
  final bool enabled;

  const ShimmerLoading({super.key, required this.child, this.enabled = true});

  /// One sweep plus its rest.
  static const Duration period = Duration(milliseconds: 1800);

  /// The share of [period] spent sweeping; the rest is the pause before the next glint.
  static const double _sweepShare = 0.7;

  /// How far the glint leans: it drops this much for every pixel it runs across.
  static const double _slope = 0.28;

  static const Color baseColor = AppColors.bgMuted;
  static const Color highlightColor = AppColors.bgDefault;

  /// One clock for every scope, so separate skeletons sweep in step.
  static final Stopwatch _clock = Stopwatch()..start();

  /// The glint for a screen [screenWidth] wide, in the coordinates of a box whose top-left sits
  /// at [origin] on screen.
  static Shader _shaderFor({required double screenWidth, required Offset origin}) {
    final micros = _clock.elapsedMicroseconds % period.inMicroseconds;
    final phase = micros / period.inMicroseconds;
    final travel = phase < _sweepShare ? Curves.easeInOutSine.transform(phase / _sweepShare) : 1.0;

    // A band one screen wide, slid from fully off the left edge to fully off the right.
    final left = screenWidth * (travel * 2 - 1);
    final from = Offset(left, 0) - origin;
    final to = Offset(left + screenWidth, screenWidth * _slope) - origin;
    return ui.Gradient.linear(
      from,
      to,
      const [baseColor, highlightColor, baseColor],
      const [0.32, 0.5, 0.68],
    );
  }

  @override
  State<ShimmerLoading> createState() => _ShimmerLoadingState();
}

class _ShimmerLoadingState extends State<ShimmerLoading> with SingleTickerProviderStateMixin {
  /// Only a frame source: the glint's position comes from the shared clock.
  late final AnimationController _ticker = AnimationController(vsync: this, duration: ShimmerLoading.period);

  bool get _shouldAnimate => widget.enabled && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);

  void _sync() {
    if (_shouldAnimate) {
      if (!_ticker.isAnimating) _ticker.repeat();
    } else if (_ticker.isAnimating) {
      _ticker.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(ShimmerLoading oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ShimmerScope(ticker: _ticker, animating: _shouldAnimate, child: widget.child);
  }
}

class _ShimmerScope extends InheritedWidget {
  final Listenable ticker;
  final bool animating;

  const _ShimmerScope({required this.ticker, required this.animating, required super.child});

  @override
  bool updateShouldNotify(_ShimmerScope oldWidget) => ticker != oldWidget.ticker || animating != oldWidget.animating;
}

/// One placeholder block. It catches the glint of the nearest [ShimmerLoading] and paints flat
/// without one.
///
/// Sizes like a childless [Container]: a missing [width] or [height] fills the space offered, or
/// collapses to nothing where that space is unbounded.
class ShimmerBox extends StatelessWidget {
  final double? width;
  final double? height;
  final BorderRadius borderRadius;
  final bool isCircle;

  const ShimmerBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = UIRadius.sm,
  }) : isCircle = false;

  /// A line of text: [height] is the text's size, with the softer corners text placeholders use.
  const ShimmerBox.line({super.key, this.width, required double this.height})
    : borderRadius = UIRadius.xs,
      isCircle = false;

  /// A pill, for chips, tags and buttons.
  const ShimmerBox.pill({super.key, this.width, required double this.height})
    : borderRadius = UIRadius.pill,
      isCircle = false;

  /// A round placeholder, for avatars and icon wells.
  const ShimmerBox.circle({super.key, required double size})
    : width = size,
      height = size,
      borderRadius = UIRadius.none,
      isCircle = true;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_ShimmerScope>();
    final animating = scope != null && scope.animating;

    return LimitedBox(
      // Only a missing dimension collapses in unbounded space; a given one always holds.
      maxWidth: width == null ? 0 : double.infinity,
      maxHeight: height == null ? 0 : double.infinity,
      child: SizedBox(
        width: width ?? double.infinity,
        height: height ?? double.infinity,
        child: CustomPaint(
          painter: _BonePainter(
            repaint: animating ? scope.ticker : null,
            screenWidth: MediaQuery.sizeOf(context).width,
            // Read at paint time, after layout, so a box that scrolls or slides in stays in step.
            originOf: animating ? () => _originOf(context) : null,
            borderRadius: borderRadius,
            isCircle: isCircle,
          ),
        ),
      ),
    );
  }

  static Offset? _originOf(BuildContext context) {
    if (!context.mounted) return null;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    // A list gives a kept-alive card scrolled out of view a zero transform, which leaves it no place on screen.
    final origin = box.localToGlobal(Offset.zero);
    return origin.isFinite ? origin : null;
  }
}

class _BonePainter extends CustomPainter {
  final double screenWidth;
  final Offset? Function()? originOf;
  final BorderRadius borderRadius;
  final bool isCircle;

  _BonePainter({
    required super.repaint,
    required this.screenWidth,
    required this.originOf,
    required this.borderRadius,
    required this.isCircle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint()..color = ShimmerLoading.baseColor;
    final origin = originOf?.call();
    if (origin != null && screenWidth > 0) {
      paint.shader = ShimmerLoading._shaderFor(screenWidth: screenWidth, origin: origin);
    }

    final rect = Offset.zero & size;
    if (isCircle) {
      canvas.drawOval(rect, paint);
    } else {
      canvas.drawRRect(borderRadius.toRRect(rect), paint);
    }
  }

  @override
  bool shouldRepaint(_BonePainter oldDelegate) =>
      oldDelegate.screenWidth != screenWidth ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.isCircle != isCircle ||
      (oldDelegate.originOf == null) != (originOf == null);
}
