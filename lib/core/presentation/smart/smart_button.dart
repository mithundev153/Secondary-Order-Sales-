import 'dart:async';

import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart_depth.dart';
import 'package:secondary_sales/core/presentation/smart/smart_pressable.dart';
import 'package:secondary_sales/core/presentation/smart/smart_tone.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

enum SmartButtonVariant { primary, secondary, outline, ghost, danger }

enum SmartButtonSize {
  sm(36, 13, UISpace.space3),
  md(44, 14, UISpace.space4),
  lg(52, 15, UISpace.space5);

  const SmartButtonSize(this.height, this.fontSize, this.padding);

  final double height;
  final double fontSize;
  final double padding;
}

/// A button that looks after itself.
///
/// - Give [onPressed] an `async` function and the button shows a spinner and ignores taps until
///   it finishes — no `isLoading` flag to keep in sync, and no double submits. [loading] still
///   forces the spinner when the work runs elsewhere (a bloc).
/// - Without [onPressed] it is disabled and says so in its colour.
/// - It is 3D (see [Smart3D]): the face sits on a darker lip and sinks into it when pressed, with
///   a light haptic.
///
/// ```dart
/// SmartButton.primary(label: 'Sign in', icon: Icons.login_rounded, onPressed: () async => save());
/// SmartButton.outline(label: 'Cancel', onPressed: () => Navigator.pop(context));
/// ```
class SmartButton extends StatefulWidget {
  final String label;
  final FutureOr<void> Function()? onPressed;
  final SmartButtonVariant variant;
  final SmartButtonSize size;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool loading;

  /// Fill the width of its parent; otherwise as wide as its content.
  final bool expand;

  const SmartButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = SmartButtonVariant.primary,
    this.size = SmartButtonSize.lg,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.expand = true,
  });

  const SmartButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = SmartButtonSize.lg,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.expand = true,
  }) : variant = SmartButtonVariant.primary;

  const SmartButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = SmartButtonSize.lg,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.expand = true,
  }) : variant = SmartButtonVariant.secondary;

  const SmartButton.outline({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = SmartButtonSize.lg,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.expand = true,
  }) : variant = SmartButtonVariant.outline;

  const SmartButton.ghost({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = SmartButtonSize.md,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.expand = false,
  }) : variant = SmartButtonVariant.ghost;

  const SmartButton.danger({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = SmartButtonSize.lg,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.expand = true,
  }) : variant = SmartButtonVariant.danger;

  @override
  State<SmartButton> createState() => _SmartButtonState();
}

class _SmartButtonState extends State<SmartButton> {
  bool _running = false;

  bool get _busy => widget.loading || _running;

  bool get _enabled => widget.onPressed != null;

  Future<void> _handleTap() async {
    final action = widget.onPressed;
    if (action == null || _busy) return;

    final result = action();
    if (result is! Future) return;

    setState(() => _running = true);
    try {
      await result;
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  /// The face colour, the ink on it, an edge colour (outline only), and whether it is raised —
  /// a raised button sits on a darker lip and casts a shadow tinted with its own colour.
  ({Color face, Color ink, Color? edge, bool raised}) _look() {
    if (!_enabled) {
      return switch (widget.variant) {
        SmartButtonVariant.primary || SmartButtonVariant.danger => (
          face: AppColors.disabledPrimary,
          ink: AppColors.fgInverse,
          edge: null,
          raised: false,
        ),
        _ => (face: AppColors.bgMuted, ink: AppColors.fgFaint, edge: null, raised: false),
      };
    }

    return switch (widget.variant) {
      SmartButtonVariant.primary => (face: AppColors.primary, ink: AppColors.fgInverse, edge: null, raised: true),
      SmartButtonVariant.secondary => (face: AppColors.brand50, ink: AppColors.brand700, edge: null, raised: true),
      SmartButtonVariant.outline => (
        face: AppColors.bgDefault,
        ink: AppColors.fgDefault,
        edge: AppColors.borderStrong,
        raised: true,
      ),
      SmartButtonVariant.ghost => (face: Colors.transparent, ink: AppColors.primary, edge: null, raised: false),
      SmartButtonVariant.danger => (face: SmartTone.danger.strong, ink: AppColors.fgInverse, edge: null, raised: true),
    };
  }

  @override
  Widget build(BuildContext context) {
    final look = _look();
    final size = widget.size;
    final style = Theme.of(context).textTheme.labelLarge?.copyWith(
      color: look.ink,
      fontSize: size.fontSize,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.1,
    );
    final iconSize = size.fontSize + 4;

    final content = AnimatedSwitcher(
      duration: SmartMotion.fast,
      child: _busy
          ? SizedBox(
              key: const ValueKey('spinner'),
              width: iconSize,
              height: iconSize,
              child: CircularProgressIndicator(strokeWidth: 2.2, color: look.ink),
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: iconSize, color: look.ink),
                  const SizedBox(width: UISpace.space2),
                ],
                Flexible(
                  child: Text(widget.label, style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                if (widget.trailingIcon != null) ...[
                  const SizedBox(width: UISpace.space2),
                  Icon(widget.trailingIcon, size: iconSize, color: look.ink),
                ],
              ],
            ),
    );

    // Raised: the face sits on a lip of its own colour, darker; pressing pushes the face down onto
    // it. While busy the button stays pressed in.
    final lip = look.raised ? Smart3D.lip(size.height) : 0.0;
    final lipColor = look.edge != null ? look.edge! : Smart3D.darken(look.face, 0.12);
    final shadowTint = look.face == AppColors.bgDefault || look.face == AppColors.brand50
        ? AppColors.steel900
        : look.face;

    Widget build3d(BuildContext context, bool pressed) {
      final sunk = pressed || _busy;
      final drop = sunk ? lip * 0.75 : 0.0;

      return SizedBox(
        height: size.height + lip,
        width: widget.expand ? double.infinity : null,
        child: Stack(
          children: [
            if (lip > 0)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                top: lip,
                child: AnimatedContainer(
                  duration: SmartMotion.fast,
                  decoration: BoxDecoration(
                    color: lipColor,
                    borderRadius: UIRadius.lg,
                    boxShadow: Smart3D.shadow(SmartDepth.mid, tint: shadowTint, pressed: sunk),
                  ),
                ),
              ),
            AnimatedContainer(
              duration: SmartMotion.fast,
              curve: SmartMotion.curve,
              margin: EdgeInsets.only(top: drop, bottom: lip - drop),
              height: size.height,
              width: widget.expand ? double.infinity : null,
              padding: EdgeInsets.symmetric(horizontal: size.padding),
              decoration: BoxDecoration(
                gradient: look.face == Colors.transparent ? null : Smart3D.surface(look.face, strength: 1.6),
                color: look.face == Colors.transparent ? Colors.transparent : null,
                borderRadius: UIRadius.lg,
                border: look.edge != null ? Border.all(color: look.edge!, width: 1.2) : null,
              ),
              foregroundDecoration: look.raised ? Smart3D.sheen(UIRadius.lg) : null,
              // Centred, but only as wide as the label unless [expand].
              child: Center(widthFactor: 1, child: content),
            ),
          ],
        ),
      );
    }

    return Semantics(
      button: true,
      enabled: _enabled && !_busy,
      label: widget.label,
      excludeSemantics: true,
      child: SmartPressable(onTap: _enabled && !_busy ? _handleTap : null, builder: build3d),
    );
  }
}

/// A square icon button on a soft fill, for app bars and card corners, with an optional count badge.
class SmartIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final int badge;
  final SmartTone tone;
  final double size;

  const SmartIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.badge = 0,
    this.tone = SmartTone.neutral,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    Widget face(bool pressed) => AnimatedContainer(
      duration: SmartMotion.fast,
      width: size,
      height: size,
      transform: Matrix4.translationValues(0, pressed ? 1.5 : 0, 0),
      decoration: BoxDecoration(
        gradient: Smart3D.surface(tone.soft, strength: 1.4),
        borderRadius: UIRadius.md,
        border: Border.all(color: Smart3D.darken(tone.soft, 0.05)),
        boxShadow: Smart3D.shadow(SmartDepth.low, pressed: pressed),
      ),
      foregroundDecoration: Smart3D.sheen(UIRadius.md, alpha: 0.6),
      child: Icon(icon, size: size * 0.5, color: onPressed == null ? AppColors.fgFaint : tone.ink),
    );

    return Semantics(
      button: true,
      label: tooltip,
      child: SmartPressable(
        onTap: onPressed,
        builder: (context, pressed) => Stack(
          clipBehavior: Clip.none,
          children: [
            face(pressed),
            if (badge > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 18),
                  height: 18,
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: Smart3D.surface(AppColors.danger, strength: 1.5),
                    borderRadius: UIRadius.pill,
                    border: Border.all(color: AppColors.bgDefault, width: 2),
                    boxShadow: Smart3D.glow(AppColors.danger, alpha: 0.35, blur: 8),
                  ),
                  child: Text(
                    badge > 99 ? '99+' : '$badge',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.fgInverse,
                      fontSize: 10,
                      height: 1,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
