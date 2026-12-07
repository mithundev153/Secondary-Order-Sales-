import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:secondary_sales/core/presentation/smart/smart_depth.dart';
import 'package:secondary_sales/core/presentation/smart/smart_tone.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A short message that slides down from the top, stays a few seconds and slides away; swipe it
/// up to close it sooner. A new toast replaces the one showing. Errors buzz.
///
/// ```dart
/// SmartToast.success(context, 'Order saved');
/// SmartToast.error(context, 'No internet connection');
/// ```
abstract final class SmartToast {
  static OverlayEntry? _current;
  static Timer? _timer;

  static void success(BuildContext context, String message) =>
      show(context, message, tone: SmartTone.success, icon: Icons.check_circle_rounded);

  static void error(BuildContext context, String message) =>
      show(context, message, tone: SmartTone.danger, icon: Icons.error_rounded);

  static void warning(BuildContext context, String message) =>
      show(context, message, tone: SmartTone.warning, icon: Icons.warning_amber_rounded);

  static void info(BuildContext context, String message) =>
      show(context, message, tone: SmartTone.info, icon: Icons.info_rounded);

  static void show(
    BuildContext context,
    String message, {
    SmartTone tone = SmartTone.neutral,
    IconData icon = Icons.notifications_rounded,
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    dismiss();
    if (tone == SmartTone.danger) HapticFeedback.heavyImpact();

    final key = GlobalKey<_ToastState>();
    final entry = OverlayEntry(
      builder: (_) => _Toast(key: key, message: message, tone: tone, icon: icon, onGone: dismiss),
    );
    _current = entry;
    overlay.insert(entry);
    _timer = Timer(duration, () => key.currentState?.hide());
  }

  /// Removes the toast now, without its exit animation.
  static void dismiss() {
    _timer?.cancel();
    _timer = null;
    _current?.remove();
    _current = null;
  }
}

class _Toast extends StatefulWidget {
  final String message;
  final SmartTone tone;
  final IconData icon;
  final VoidCallback onGone;

  const _Toast({super.key, required this.message, required this.tone, required this.icon, required this.onGone});

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: SmartMotion.slow)
    ..forward();

  Future<void> hide() async {
    if (!mounted) return;
    await _controller.reverse();
    widget.onGone();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + UISpace.space2;
    final animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack, reverseCurve: Curves.easeIn);

    return Positioned(
      top: top,
      left: UISpace.paddingM,
      right: UISpace.paddingM,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, -1.4), end: Offset.zero).animate(animation),
        child: FadeTransition(
          opacity: _controller,
          child: Dismissible(
            key: const ValueKey('smart-toast'),
            direction: DismissDirection.up,
            onDismissed: (_) => widget.onGone(),
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: UISpace.space4, vertical: UISpace.space3),
                decoration: BoxDecoration(
                  gradient: Smart3D.surface(AppColors.bgInverse, strength: 2),
                  borderRadius: UIRadius.xl,
                  boxShadow: Smart3D.shadow(SmartDepth.high),
                ),
                foregroundDecoration: Smart3D.sheen(UIRadius.xl, alpha: 0.12),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        gradient: Smart3D.surface(widget.tone.strong, strength: 1.6),
                        shape: BoxShape.circle,
                        boxShadow: Smart3D.glow(widget.tone.strong, alpha: 0.5, blur: 10),
                      ),
                      child: Icon(widget.icon, size: 18, color: AppColors.fgInverse),
                    ),
                    const SizedBox(width: UISpace.space3),
                    Expanded(
                      child: Text(
                        widget.message,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.fgInverse,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
