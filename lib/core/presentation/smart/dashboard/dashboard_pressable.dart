import 'package:flutter/widgets.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_motion.dart';

/// Tap target that sinks slightly while pressed, for tactile feedback on tiles and buttons.
class DashboardPressable extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const DashboardPressable({super.key, required this.child, required this.onTap});

  @override
  State<DashboardPressable> createState() => _DashboardPressableState();
}

class _DashboardPressableState extends State<DashboardPressable> with SingleTickerProviderStateMixin {
  static const double _pressedScale = 0.97;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 110),
    reverseDuration: DashboardMotion.quick,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 1,
    end: _pressedScale,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut, reverseCurve: Curves.easeOutBack));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _press() {
    if (!(MediaQuery.maybeDisableAnimationsOf(context) ?? false)) _controller.forward();
  }

  void _release() => _controller.reverse();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _press(),
      onTapUp: (_) => _release(),
      onTapCancel: _release,
      onTap: widget.onTap,
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}
