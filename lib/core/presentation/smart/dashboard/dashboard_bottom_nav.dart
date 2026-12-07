import 'package:flutter/material.dart';
import 'package:secondary_sales/core/constants/app_test_keys.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_motion.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/theme/app_shadows.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

class DashboardBottomNavItem {
  /// SVG asset of the icon.
  final String icon;
  final String label;

  const DashboardBottomNavItem({required this.icon, required this.label});
}

/// Floating pill navigation of the role dashboards' shells: a white bar inset from the screen edges,
/// the current tab's icon on a tinted pill.
class DashboardBottomNav extends StatelessWidget {
  final List<DashboardBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const DashboardBottomNav({super.key, required this.items, required this.currentIndex, required this.onTap});

  static const double _height = 68;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(UISpace.paddingM, 0, UISpace.paddingM, UISpace.paddingM),
      child: Container(
        height: _height,
        padding: const EdgeInsets.symmetric(horizontal: UISpace.space1Half),
        decoration: const BoxDecoration(
          color: AppColors.bgDefault,
          borderRadius: UIRadius.xxlPlus,
          boxShadow: AppShadows.floating,
        ),
        child: Row(
          children: [
            for (final (i, item) in items.indexed)
              Expanded(
                child: _NavItem(
                  key: AppTestKeys.homeNavItem(i),
                  item: item,
                  selected: i == currentIndex,
                  onTap: () => onTap(i),
                ),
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

  static const double _pillWidth = 52;
  static const double _pillHeight = 30;
  static const double _iconSize = 22;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.fgMuted;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: DashboardMotion.of(context, DashboardMotion.quick),
              curve: DashboardMotion.standard,
              width: _pillWidth,
              height: _pillHeight,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppColors.brand50 : AppColors.transparent,
                borderRadius: UIRadius.pill,
              ),
              child: AssetSvgWidget(url: item.icon, width: _iconSize, height: _iconSize, color: color),
            ),
            const SizedBox(height: UISpace.space0),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Caption(item.label, color: color, maxLines: 1),
            ),
          ],
        ),
      ),
    );
  }
}
