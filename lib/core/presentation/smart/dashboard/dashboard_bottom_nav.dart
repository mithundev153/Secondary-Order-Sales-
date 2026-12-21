import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gbserp/core/constants/app_test_keys.dart';
import 'package:gbserp/core/presentation/smart/dashboard/dashboard_motion.dart';
import 'package:gbserp/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:gbserp/core/presentation/smart/texts/bodys.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';

class DashboardBottomNavItem {
  /// SVG asset of the icon.
  final String icon;
  final String label;

  /// A count on the icon (e.g. orders waiting to sync); 0 shows none.
  final int badge;

  /// The badge in red rather than orange: something needs the user (e.g. a failed sync).
  final bool badgeAlert;

  const DashboardBottomNavItem({required this.icon, required this.label, this.badge = 0, this.badgeAlert = false});
}

/// The round button in the middle of the bar: the screen's main action (e.g. New sales order).
class DashboardBottomNavAction {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const DashboardBottomNavAction({required this.icon, required this.label, required this.onTap});
}

/// Floating navigation of the dashboard shell in the brand blue (the splash's #004A9C, deepening
/// to brand 800): a pill inset from the screen edges, the tabs split either side of a round
/// button in the middle, and a soft light tile under the current tab.
///
/// On a tap the tile stretches towards the new tab — its leading edge first, the trailing edge
/// catching up — the new icon hops with a ripple behind it, and the round button turns as it is
/// pressed. Taps give a light haptic; all motion stops when the phone asks for reduced motion.
class DashboardBottomNav extends StatefulWidget {
  final List<DashboardBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final DashboardBottomNavAction? action;

  const DashboardBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.action,
  });

  static const double _height = 64;
  static const double _actionSize = 58;

  /// How far the round button rises above the bar.
  static const double _rise = 10;

  /// The bar: brand 600 (the splash blue) at the top to brand 800 at the foot.
  static const _barTop = AppColors.brand600;
  static const _barFoot = AppColors.brand800;

  @override
  State<DashboardBottomNav> createState() => _DashboardBottomNavState();
}

class _DashboardBottomNavState extends State<DashboardBottomNav> with SingleTickerProviderStateMixin {
  late final AnimationController _move = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));

  /// The tab the tile is leaving.
  late int _from = widget.currentIndex;

  @override
  void didUpdateWidget(DashboardBottomNav old) {
    super.didUpdateWidget(old);
    if (old.currentIndex != widget.currentIndex) {
      _from = old.currentIndex;
      if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
        _move.value = 1;
      } else {
        _move.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final main = widget.action;
    // With the action, its slot sits in the middle: tabs before it, then tabs after it.
    final half = main == null ? items.length : (items.length + 1) ~/ 2;
    final slots = items.length + (main == null ? 0 : 1);
    int slotOf(int item) => main != null && item >= half ? item + 1 : item;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(UISpace.paddingM, 0, UISpace.paddingM, UISpace.paddingM),
      child: SizedBox(
        height: DashboardBottomNav._height + (main == null ? 0 : DashboardBottomNav._rise),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              height: DashboardBottomNav._height,
              decoration: const BoxDecoration(
                borderRadius: UIRadius.pill,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [DashboardBottomNav._barTop, DashboardBottomNav._barFoot],
                ),
                boxShadow: [BoxShadow(color: Color(0x4D003064), blurRadius: 24, offset: Offset(0, 10))],
              ),
              padding: const EdgeInsets.symmetric(horizontal: UISpace.space1Half),
              child: LayoutBuilder(
                builder: (context, box) {
                  final slot = box.maxWidth / slots;
                  const inset = 4.0;
                  final fromLeft = slotOf(_from) * slot + inset;
                  final toLeft = slotOf(widget.currentIndex) * slot + inset;
                  final width = slot - inset * 2;
                  final right = toLeft >= fromLeft;

                  return Stack(
                    children: [
                      // The light tile: the edge in the direction of travel leads, the other
                      // follows, so it stretches on the way and settles with a small bounce.
                      AnimatedBuilder(
                        animation: _move,
                        builder: (context, _) {
                          final t = _move.value;
                          final lead = Curves.easeOutCubic.transform((t / 0.7).clamp(0.0, 1.0));
                          final trail = Curves.easeOutBack.transform(((t - 0.2) / 0.8).clamp(0.0, 1.0));
                          final leftEdge = lerpDouble(fromLeft, toLeft, right ? trail : lead)!;
                          final rightEdge = lerpDouble(fromLeft + width, toLeft + width, right ? lead : trail)!;
                          final start = math.min(leftEdge, rightEdge - 24);
                          return Positioned(
                            left: start,
                            width: math.max(24.0, rightEdge - start),
                            top: 7,
                            bottom: 7,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                              ),
                            ),
                          );
                        },
                      ),
                      Row(
                        children: [
                          for (final (i, item) in items.indexed) ...[
                            if (main != null && i == half) const Spacer(),
                            Expanded(
                              child: _NavItem(
                                key: AppTestKeys.homeNavItem(i),
                                item: item,
                                selected: i == widget.currentIndex,
                                onTap: () {
                                  if (i == widget.currentIndex) return;
                                  HapticFeedback.selectionClick();
                                  widget.onTap(i);
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
            if (main != null)
              Positioned(
                top: 0,
                child: _MainAction(action: main, size: DashboardBottomNav._actionSize),
              ),
          ],
        ),
      ),
    );
  }
}

/// One tab: on becoming current its icon hops (up, then lands with a squash) and a ring ripples
/// out behind it; colours cross-fade to white.
class _NavItem extends StatefulWidget {
  final DashboardBottomNavItem item;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({super.key, required this.item, required this.selected, required this.onTap});

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> with SingleTickerProviderStateMixin {
  late final AnimationController _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
    value: 1,
  );

  static const double _iconSize = 21;

  @override
  void didUpdateWidget(_NavItem old) {
    super.didUpdateWidget(old);
    if (widget.selected && !old.selected && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      _hop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final selected = widget.selected;
    final quick = DashboardMotion.of(context, DashboardMotion.quick);
    // Current tab white; the others the brand's light blue, readable on the bar.
    final color = selected ? Colors.white : AppColors.brand100;

    return Semantics(
      button: true,
      selected: selected,
      label: item.badge > 0 ? '${item.label}, ${item.badge}' : item.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _hop,
              builder: (context, child) {
                final t = _hop.value;
                // Up and back in the first 60%, then a small squash on landing.
                final up = t < 0.6 ? math.sin(t / 0.6 * math.pi) : 0.0;
                final land = t >= 0.6 ? math.sin((t - 0.6) / 0.4 * math.pi) : 0.0;
                final ripple = Curves.easeOut.transform((t / 0.75).clamp(0.0, 1.0));
                return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    if (t < 1)
                      Container(
                        width: 18 + 30 * ripple,
                        height: 18 + 30 * ripple,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withValues(alpha: 0.45 * (1 - ripple)), width: 2),
                        ),
                      ),
                    Transform.translate(
                      offset: Offset(0, -6 * up),
                      child: Transform.scale(
                        scaleX: (selected ? 1.08 : 1) + 0.08 * land,
                        scaleY: (selected ? 1.08 : 1) - 0.1 * land + 0.06 * up,
                        child: child,
                      ),
                    ),
                  ],
                );
              },
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  TweenAnimationBuilder<Color?>(
                    tween: ColorTween(end: color),
                    duration: quick,
                    builder: (context, c, _) => AssetSvgWidget(url: item.icon, width: _iconSize, height: _iconSize, color: c),
                  ),
                  if (item.badge > 0)
                    Positioned(
                      right: -9,
                      top: -6,
                      child: _Badge(count: item.badge, alert: item.badgeAlert),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 3),
            AnimatedSlide(
              offset: selected ? Offset.zero : const Offset(0, 0.08),
              duration: DashboardMotion.of(context, DashboardMotion.slide),
              curve: Curves.easeOutBack,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: CaptionSmall(item.label, color: color, maxLines: 1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final int count;
  final bool alert;

  const _Badge({required this.count, required this.alert});

  @override
  Widget build(BuildContext context) {
    // A new count pops in.
    return TweenAnimationBuilder<double>(
      key: ValueKey(count),
      tween: Tween(begin: 0.4, end: 1),
      duration: DashboardMotion.of(context, DashboardMotion.slide),
      curve: Curves.elasticOut,
      builder: (context, s, child) => Transform.scale(scale: s, child: child),
      child: Container(
        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: alert ? AppColors.danger : AppColors.warning,
          borderRadius: UIRadius.pill,
          border: Border.all(color: DashboardBottomNav._barTop, width: 2),
        ),
        child: Text(
          count > 99 ? '99+' : '$count',
          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, height: 1.1),
        ),
      ),
    );
  }
}

/// The round main action: the brand's bright blue (300 to 500) in a white ring, so it stands out
/// from the bar. It sinks under the finger, and its plus turns a quarter on each tap.
class _MainAction extends StatefulWidget {
  final DashboardBottomNavAction action;
  final double size;

  const _MainAction({required this.action, required this.size});

  @override
  State<_MainAction> createState() => _MainActionState();
}

class _MainActionState extends State<_MainAction> {
  bool _down = false;
  double _turns = 0;

  void _press(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final slide = DashboardMotion.of(context, DashboardMotion.slide);
    return Semantics(
      button: true,
      label: widget.action.label,
      excludeSemantics: true,
      child: Tooltip(
        message: widget.action.label,
        child: GestureDetector(
          onTapDown: (_) => _press(true),
          onTapCancel: () => _press(false),
          onTapUp: (_) => _press(false),
          onTap: () {
            HapticFeedback.lightImpact();
            setState(() => _turns += 0.25);
            widget.action.onTap();
          },
          child: AnimatedScale(
            scale: _down ? 0.9 : 1,
            duration: DashboardMotion.of(context, DashboardMotion.quick),
            curve: _down ? DashboardMotion.standard : Curves.elasticOut,
            child: AnimatedContainer(
              duration: DashboardMotion.of(context, DashboardMotion.quick),
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.brand300, AppColors.brand500],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x660057B8),
                    blurRadius: _down ? 8 : 16,
                    offset: Offset(0, _down ? 3 : 6),
                  ),
                ],
              ),
              child: AnimatedRotation(
                turns: _turns,
                duration: slide,
                curve: Curves.easeOutBack,
                child: Icon(widget.action.icon, color: Colors.white, size: 28),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
