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

/// Floating dark navigation of the dashboard shell: a navy pill inset from the screen edges, the
/// tabs split either side of a round brand button in the middle, and a soft light tile sliding
/// under the current tab. Taps give a light haptic; motion stops when the phone asks for reduced
/// motion.
class DashboardBottomNav extends StatelessWidget {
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

  static const _navy = Color(0xFF111C33);
  static const _navyLight = Color(0xFF1C2B4A);

  @override
  Widget build(BuildContext context) {
    final main = action;
    // With the action, its slot sits in the middle: tabs before it, then tabs after it.
    final half = main == null ? items.length : (items.length + 1) ~/ 2;
    final slots = items.length + (main == null ? 0 : 1);
    int slotOf(int item) => main != null && item >= half ? item + 1 : item;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(UISpace.paddingM, 0, UISpace.paddingM, UISpace.paddingM),
      child: SizedBox(
        height: _height + (main == null ? 0 : _rise),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              height: _height,
              decoration: const BoxDecoration(
                borderRadius: UIRadius.pill,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_navyLight, _navy],
                ),
                boxShadow: [BoxShadow(color: Color(0x40111C33), blurRadius: 24, offset: Offset(0, 10))],
              ),
              padding: const EdgeInsets.symmetric(horizontal: UISpace.space1Half),
              child: LayoutBuilder(
                builder: (context, box) {
                  final slot = box.maxWidth / slots;
                  return Stack(
                    children: [
                      // The light tile under the current tab, sliding to the next one.
                      AnimatedPositioned(
                        duration: DashboardMotion.of(context, DashboardMotion.slide),
                        curve: Curves.easeOutBack,
                        left: slotOf(currentIndex) * slot + 4,
                        top: 7,
                        bottom: 7,
                        width: slot - 8,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (final (i, item) in items.indexed) ...[
                            if (main != null && i == half) const Spacer(),
                            Expanded(
                              child: _NavItem(
                                key: AppTestKeys.homeNavItem(i),
                                item: item,
                                selected: i == currentIndex,
                                onTap: () {
                                  if (i == currentIndex) return;
                                  HapticFeedback.selectionClick();
                                  onTap(i);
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
                child: _MainAction(action: main, size: _actionSize, ring: _navyLight),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final DashboardBottomNavItem item;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({super.key, required this.item, required this.selected, required this.onTap});

  static const double _iconSize = 21;

  @override
  Widget build(BuildContext context) {
    final quick = DashboardMotion.of(context, DashboardMotion.quick);
    final color = selected ? Colors.white : Colors.white.withValues(alpha: 0.62);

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
            // The icon pops a little on becoming current.
            AnimatedScale(
              scale: selected ? 1.08 : 1,
              duration: DashboardMotion.of(context, DashboardMotion.slide),
              curve: Curves.easeOutBack,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  TweenAnimationBuilder<Color?>(
                    tween: ColorTween(end: color),
                    duration: quick,
                    builder: (context, c, _) =>
                        AssetSvgWidget(url: item.icon, width: _iconSize, height: _iconSize, color: c),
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
    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: alert ? AppColors.danger : AppColors.warning,
        borderRadius: UIRadius.pill,
        border: Border.all(color: DashboardBottomNav._navy, width: 2),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, height: 1.1),
      ),
    );
  }
}

/// The round main action: brand gradient in a navy ring, pressing down a little under the finger.
class _MainAction extends StatefulWidget {
  final DashboardBottomNavAction action;
  final double size;
  final Color ring;

  const _MainAction({required this.action, required this.size, required this.ring});

  @override
  State<_MainAction> createState() => _MainActionState();
}

class _MainActionState extends State<_MainAction> {
  bool _down = false;

  void _press(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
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
          child: AnimatedScale(
            scale: _down ? 0.92 : 1,
            duration: DashboardMotion.of(context, DashboardMotion.quick),
            curve: DashboardMotion.standard,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: widget.ring, width: 4),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.brand400, AppColors.brand600],
                ),
                boxShadow: const [BoxShadow(color: Color(0x660057B8), blurRadius: 16, offset: Offset(0, 6))],
              ),
              child: Icon(widget.action.icon, color: Colors.white, size: 28),
            ),
          ),
        ),
      ),
    );
  }
}
