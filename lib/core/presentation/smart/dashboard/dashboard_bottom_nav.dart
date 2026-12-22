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
/// On a tap the tile slides to the new tab and its icon turns white. Taps give a light haptic;
/// all motion stops when the phone asks for reduced motion.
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
  late final AnimationController _move = AnimationController(vsync: this, duration: const Duration(milliseconds: 260));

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

                  return Stack(
                    children: [
                      // The light tile, sliding to the new tab.
                      AnimatedBuilder(
                        animation: _move,
                        builder: (context, _) {
                          final t = Curves.easeOutCubic.transform(_move.value);
                          return Positioned(
                            left: lerpDouble(fromLeft, toLeft, t),
                            width: width,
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

/// One tab: its colours cross-fade to white and its icon grows a touch when it becomes current.
class _NavItem extends StatelessWidget {
  final DashboardBottomNavItem item;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({super.key, required this.item, required this.selected, required this.onTap});

  static const double _iconSize = 21;

  @override
  Widget build(BuildContext context) {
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
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: selected ? 1.06 : 1,
              duration: quick,
              curve: Curves.easeOut,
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
            FittedBox(
              fit: BoxFit.scaleDown,
              child: CaptionSmall(item.label, color: color, maxLines: 1),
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
    return SizedBox(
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
/// from the bar. It floats gently up and down all the time (a few points, slowly), its shadow
/// softening as it rises; it sinks a little under the finger. Still when the phone asks for
/// reduced motion.
class _MainAction extends StatefulWidget {
  final DashboardBottomNavAction action;
  final double size;

  const _MainAction({required this.action, required this.size});

  @override
  State<_MainAction> createState() => _MainActionState();
}

class _MainActionState extends State<_MainAction> with SingleTickerProviderStateMixin {
  bool _down = false;

  /// The float: up and back, 1.8 s each way.
  late final AnimationController _float = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
  late final Animation<double> _rise = CurvedAnimation(parent: _float, curve: Curves.easeInOutSine);

  /// How far it rises at the top of the float.
  static const double _lift = 4;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _float
        ..stop()
        ..value = 0;
    } else if (!_float.isAnimating) {
      _float.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  void _press(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final button = AnimatedScale(
      scale: _down ? 0.94 : 1,
      duration: DashboardMotion.of(context, DashboardMotion.quick),
      curve: DashboardMotion.standard,
      child: Container(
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
        ),
        child: Icon(widget.action.icon, color: Colors.white, size: 28),
      ),
    );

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
            widget.action.onTap();
          },
          child: AnimatedBuilder(
            animation: _rise,
            child: button,
            builder: (context, child) {
              // Pressed, it settles back down; otherwise it rides the float.
              final t = _down ? 0.0 : _rise.value;
              return Transform.translate(
                offset: Offset(0, -_lift * t),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color.fromRGBO(0, 87, 184, 0.40 - 0.12 * t),
                        blurRadius: 14 + 8 * t,
                        offset: Offset(0, 6 + 4 * t),
                      ),
                    ],
                  ),
                  child: child,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
