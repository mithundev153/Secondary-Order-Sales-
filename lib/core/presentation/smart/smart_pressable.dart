import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:secondary_sales/core/presentation/smart/smart_tone.dart';

/// Shrinks a little while pressed and gives a light haptic on tap — the feel every tappable smart
/// widget shares. Without [onTap] it is inert.
///
/// With [builder] the child is drawn from the pressed state instead, so a 3D surface can sink
/// into the page rather than shrink.
class SmartPressable extends StatefulWidget {
  final Widget? child;
  final Widget Function(BuildContext context, bool pressed)? builder;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool haptic;
  final double scale;

  const SmartPressable({
    super.key,
    this.child,
    this.builder,
    this.onTap,
    this.onLongPress,
    this.haptic = true,
    this.scale = SmartMotion.pressScale,
  }) : assert(child != null || builder != null, 'Give SmartPressable a child or a builder');

  @override
  State<SmartPressable> createState() => _SmartPressableState();
}

class _SmartPressableState extends State<SmartPressable> {
  bool _pressed = false;

  void _set(bool pressed) {
    if (_pressed != pressed && mounted) setState(() => _pressed = pressed);
  }

  Widget _content(BuildContext context) => widget.builder?.call(context, _pressed) ?? widget.child!;

  @override
  Widget build(BuildContext context) {
    final tap = widget.onTap;
    if (tap == null && widget.onLongPress == null) {
      return widget.builder?.call(context, false) ?? widget.child!;
    }

    final content = widget.builder != null
        ? _content(context)
        : AnimatedScale(
            scale: _pressed ? widget.scale : 1,
            duration: SmartMotion.fast,
            curve: SmartMotion.curve,
            child: widget.child,
          );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: tap == null
          ? null
          : () {
              if (widget.haptic) HapticFeedback.lightImpact();
              tap();
            },
      onLongPress: widget.onLongPress,
      child: content,
    );
  }
}
