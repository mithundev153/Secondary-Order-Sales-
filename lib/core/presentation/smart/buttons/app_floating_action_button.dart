import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/theme/app_shadows.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// ======================================================
/// APP FLOATING ACTION BUTTON
/// ------------------------------------------------------
/// The page's main action, floating at the bottom corner.
///
/// - Pops in (scale + fade) when the page opens.
/// - [extended]: icon + [label] as a pill; false: the icon alone in a circle.
///   The width animates between the two, so a page can collapse it while the
///   list scrolls down and open it again on the way up
///   (see [AppFloatingActionButton.extendedOnScroll]).
/// - Shrinks a little while pressed.
///
/// Usage:
/// ```dart
/// Scaffold(
///   floatingActionButton: AppFloatingActionButton(
///     icon: Icons.add_rounded,
///     label: l10n.requestRoute,
///     extended: _extended,
///     onPressed: _create,
///   ),
/// )
/// ```
/// ======================================================
class AppFloatingActionButton extends StatefulWidget {
  final IconData icon;
  final String? label;
  final bool extended;
  final VoidCallback? onPressed;

  /// Keep it set (or unset) across rebuilds: adding or dropping it rebuilds the button and cuts
  /// an open or close animation short.
  final String? tooltip;
  final Color backgroundColor;
  final Color foregroundColor;

  /// [compactSize] tall with a smaller icon, for a list tab where the button floats over rows.
  final bool compact;

  const AppFloatingActionButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.label,
    this.extended = true,
    this.tooltip,
    this.backgroundColor = AppColors.primary,
    this.foregroundColor = AppColors.fgInverse,
    this.compact = false,
  });

  /// Material's FAB height.
  static const double size = 56.0;

  /// Height of a [compact] button: the design system's medium control.
  static const double compactSize = UISpace.controlMd;

  /// Whether a FAB over a list should be extended after [notification]:
  /// collapses while the user scrolls the list down, opens again when they
  /// scroll back up or reach the top. Horizontal lists are ignored.
  static bool? extendedOnScroll(UserScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return null;
    // The direction comes first: a drag that starts at the top reports it before the list has
    // moved, so checking the top first would keep the button open on the way down.
    switch (notification.direction) {
      case ScrollDirection.reverse:
        return false;
      case ScrollDirection.forward:
        return true;
      case ScrollDirection.idle:
        return notification.metrics.pixels <= notification.metrics.minScrollExtent ? true : null;
    }
  }

  @override
  State<AppFloatingActionButton> createState() => _AppFloatingActionButtonState();
}

class _AppFloatingActionButtonState extends State<AppFloatingActionButton> {
  bool _pressed = false;

  /// How long the button takes to open or close.
  static const _duration = Duration(milliseconds: 340);

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  /// The icon and, as [t] runs from 0 (closed) to 1 (open), the label sliding out beside it.
  /// One value drives the width, padding and label fade together, so the pill opens
  /// and closes as a single motion and can turn back mid-way.
  Widget _content(double t, {required double size, required double iconSize}) {
    final compact = widget.compact;
    final label = widget.label;
    // Closed, the padding centres the icon in a circle of [size].
    final closedPadding = (size - iconSize) / 2;
    final openPadding = compact ? UISpace.space4 : UISpace.space5;
    // The label shows only once the pill has room for it, and goes before the pill narrows.
    final labelOpacity = Curves.easeOut.transform(((t - 0.35) / 0.65).clamp(0.0, 1.0));

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: lerpDouble(closedPadding, openPadding, t)!),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Held still: a turning "+" passes through an "×" and reads as close.
          Icon(widget.icon, color: widget.foregroundColor, size: iconSize),
          if (label != null && label.isNotEmpty)
            ClipRect(
              child: Align(
                alignment: Alignment.centerLeft,
                widthFactor: t,
                child: Opacity(
                  opacity: labelOpacity,
                  child: Padding(
                    padding: EdgeInsets.only(left: compact ? UISpace.space1Half : UISpace.space2),
                    child: LabelBold(label, color: widget.foregroundColor, maxLines: 1),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final open = widget.extended && (widget.label?.isNotEmpty ?? false);
    final enabled = widget.onPressed != null;
    final compact = widget.compact;
    final size = compact ? AppFloatingActionButton.compactSize : AppFloatingActionButton.size;
    final iconSize = compact ? UISpace.iconMd : UISpace.iconLg;

    final button = AnimatedScale(
      scale: _pressed ? 0.94 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size),
          boxShadow: enabled ? AppShadows.brand : AppShadows.none,
        ),
        child: Material(
          color: enabled ? widget.backgroundColor : AppColors.fgFaint,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onPressed,
            onTapDown: enabled ? (_) => _setPressed(true) : null,
            onTapUp: enabled ? (_) => _setPressed(false) : null,
            onTapCancel: () => _setPressed(false),
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: size, minHeight: size),
              // A tween with no start begins at the current value, so the first build shows the
              // button as it is and every later change animates from wherever it has got to.
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: open ? 1 : 0),
                duration: _duration,
                curve: Curves.easeInOutCubic,
                builder: (context, t, _) => _content(t, size: size, iconSize: iconSize),
              ),
            ),
          ),
        ),
      ),
    );

    // Pops in once, when the page opens.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Transform.scale(
        scale: t,
        child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
      ),
      child: Semantics(
        button: true,
        label: widget.label ?? widget.tooltip,
        child: widget.tooltip == null ? button : Tooltip(message: widget.tooltip!, child: button),
      ),
    );
  }
}
