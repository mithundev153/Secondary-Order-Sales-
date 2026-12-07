import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_motion.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/theme/app_shadows.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// Makes a shortened figure (৳ 1.88 Cr, ৳ 62.4 L) tappable: a tap pops a dark bubble over it
/// with the figure in full (৳ 1,88,45,230), counting up from zero. It closes on a second tap,
/// a tap anywhere else, or by itself after [showFor].
///
/// Only one bubble shows at a time; opening another closes the first. With [enabled] false the
/// child is shown as it is, e.g. when the figure is small enough to be written in full already.
class DashboardAmountTooltip extends StatefulWidget {
  /// The figure in full; the bubble counts up to it.
  final double value;

  /// Writes [value] in full, and every in-between value as it counts up.
  final String Function(double value) format;

  /// A line over the figure, e.g. "Sales delivered"; null for the figure alone.
  final String? label;

  final bool enabled;
  final Widget child;

  const DashboardAmountTooltip({
    super.key,
    required this.value,
    required this.format,
    this.label,
    this.enabled = true,
    required this.child,
  });

  /// How long the bubble stays when left alone.
  static const Duration showFor = Duration(seconds: 3);

  @override
  State<DashboardAmountTooltip> createState() => _DashboardAmountTooltipState();
}

/// Which side of the figure the bubble lines up with, so it never runs off the screen.
enum _Side { start, center, end }

class _DashboardAmountTooltipState extends State<DashboardAmountTooltip> with SingleTickerProviderStateMixin {
  /// The one bubble showing anywhere, so a new one closes it.
  static _DashboardAmountTooltipState? _showing;

  static const Duration _pop = Duration(milliseconds: 420);
  static const Duration _countUp = Duration(milliseconds: 700);
  static const double _gap = UISpace.space1Half;
  static const double _arrowWidth = UISpace.space3;
  static const double _arrowHeight = UISpace.space1Half;
  static const double _arrowInset = UISpace.space4;

  final LayerLink _link = LayerLink();
  // Made up front, not lazily: a lazy one that was never tapped would be first created in
  // dispose(), when the ticker can no longer look up its TickerMode.
  late final AnimationController _controller;
  OverlayEntry? _entry;
  Timer? _timer;
  _Side _side = _Side.center;

  /// Bumped on every show, so the figure counts up afresh each time.
  int _shows = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didUpdateWidget(DashboardAmountTooltip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) {
      _remove();
      return;
    }
    // A new figure (a period switched under it): the bubble shows the new one, once this frame
    // is built.
    if (_entry != null && oldWidget.value != widget.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _entry?.markNeedsBuild());
    }
  }

  @override
  void dispose() {
    _remove();
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_entry != null) {
      _hide();
    } else {
      _show();
    }
  }

  void _show() {
    _showing?._remove();
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    HapticFeedback.selectionClick();
    _side = _sideOf();
    _shows++;
    final entry = OverlayEntry(builder: _buildBubble);
    _entry = entry;
    _showing = this;
    overlay.insert(entry);

    _controller
      ..duration = DashboardMotion.of(context, _pop)
      ..forward(from: 0);
    _timer?.cancel();
    _timer = Timer(DashboardAmountTooltip.showFor, _hide);
  }

  /// Plays the pop backwards, then takes the bubble away.
  void _hide() {
    _timer?.cancel();
    final entry = _entry;
    if (entry == null) return;
    _controller.reverse().whenCompleteOrCancel(() {
      if (_entry == entry) _remove();
    });
  }

  /// Takes the bubble away at once.
  void _remove() {
    _timer?.cancel();
    _entry?.remove();
    _entry = null;
    if (_showing == this) _showing = null;
  }

  /// Near the screen's left edge the bubble starts at the figure's left; near the right, it ends
  /// at its right; otherwise it is centred over it.
  _Side _sideOf() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return _Side.center;
    final centre = box.localToGlobal(box.size.center(Offset.zero)).dx;
    final width = MediaQuery.sizeOf(context).width;
    if (centre < width / 3) return _Side.start;
    if (centre > width * 2 / 3) return _Side.end;
    return _Side.center;
  }

  Widget _buildBubble(BuildContext context) {
    final (target, follower, arrow) = switch (_side) {
      _Side.start => (Alignment.topLeft, Alignment.bottomLeft, Alignment.bottomLeft),
      _Side.center => (Alignment.topCenter, Alignment.bottomCenter, Alignment.bottomCenter),
      _Side.end => (Alignment.topRight, Alignment.bottomRight, Alignment.bottomRight),
    };
    final label = widget.label;
    final countUp = DashboardMotion.of(context, _countUp);

    return Positioned(
      left: 0,
      top: 0,
      child: CompositedTransformFollower(
        link: _link,
        showWhenUnlinked: false,
        targetAnchor: target,
        followerAnchor: follower,
        offset: const Offset(0, -_gap),
        child: TapRegion(
          // A tap anywhere else closes it, without taking that tap away from what was hit.
          onTapOutside: (_) => _hide(),
          child: GestureDetector(
            onTap: _hide,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final t = _controller.value;
                final appear = Curves.easeOutBack.transform(t);
                return Opacity(
                  opacity: Curves.easeOut.transform((t * 1.6).clamp(0.0, 1.0)),
                  child: Transform.scale(
                    scale: 0.6 + 0.4 * appear,
                    alignment: arrow,
                    child: Transform.translate(offset: Offset(0, (1 - appear) * UISpace.space2), child: child),
                  ),
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: switch (_side) {
                  _Side.start => CrossAxisAlignment.start,
                  _Side.center => CrossAxisAlignment.center,
                  _Side.end => CrossAxisAlignment.end,
                },
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space2),
                    decoration: const BoxDecoration(
                      color: AppColors.bgInverse,
                      borderRadius: UIRadius.md,
                      boxShadow: AppShadows.md,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (label != null) ...[
                          Caption(label, color: AppColors.fgInverse.withValues(alpha: 0.72), maxLines: 1),
                          const SizedBox(height: UISpace.space0),
                        ],
                        TweenAnimationBuilder<double>(
                          key: ValueKey(_shows),
                          tween: Tween(begin: 0, end: widget.value),
                          duration: countUp,
                          curve: DashboardMotion.emphasized,
                          builder: (context, shown, _) =>
                              LabelBold(widget.format(shown), color: AppColors.fgInverse, maxLines: 1),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: _side == _Side.center ? 0 : _arrowInset),
                    child: CustomPaint(
                      size: const Size(_arrowWidth, _arrowHeight),
                      painter: const _ArrowPainter(color: AppColors.bgInverse),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;

    return CompositedTransformTarget(
      link: _link,
      child: Semantics(
        button: true,
        hint: widget.format(widget.value),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _toggle,
          child: widget.child,
        ),
      ),
    );
  }
}

/// The small point under the bubble, aimed at the figure.
class _ArrowPainter extends CustomPainter {
  final Color color;

  const _ArrowPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) => oldDelegate.color != color;
}
