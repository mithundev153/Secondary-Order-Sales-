import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_pressable.dart';
import 'package:secondary_sales/core/presentation/smart/detail/detail_hero_gradient_painter.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/presentation/smart/texts/headline.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/asset_icons.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A v2 detail page's top bar — back, a title over a subtitle, and one action — as a pinned sliver
/// for a [CustomScrollView], so it stays on screen while the rest of the header scrolls away under
/// it.
///
/// It is clear at rest, over the top of the header lifted up behind it by [extentOf], and fills in
/// with the header's gradient — painted by [painter] — as the header starts to pass beneath.
class DetailHeroBar extends StatelessWidget {
  final String title;
  final String subtitle;
  final double gutter;

  /// Width the content is capped at on wide screens; the gradient still spans the screen.
  final double maxContentWidth;

  /// Null leaves the back button out, for a page there is no going back from.
  final VoidCallback? onBack;

  /// All three, or the action is left out.
  final String? actionIcon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final DetailHeroGradientPainter painter;

  const DetailHeroBar({
    super.key,
    required this.title,
    required this.subtitle,
    required this.gutter,
    this.maxContentWidth = double.infinity,
    this.onBack,
    this.actionIcon,
    this.actionLabel,
    this.onAction,
    this.painter = const DetailHeroGradientPainter(),
  });

  static const double buttonSize = UISpace.space10 + UISpace.space1;

  // A fixed height keeps the sliver's extent exact; the title scales its text down rather than
  // overflow at very large text sizes.
  static const double _height = UISpace.space12 + UISpace.space3;

  /// How far the header scrolls under the bar while the bar's gradient fades in.
  static const double _fillDistance = UISpace.space4;

  /// The bar's height with the status bar above it — how much of the header's top it covers.
  static double extentOf(BuildContext context) => MediaQuery.paddingOf(context).top + _height;

  @override
  Widget build(BuildContext context) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _DetailHeroBarDelegate(bar: this, topInset: MediaQuery.paddingOf(context).top),
    );
  }
}

class _DetailHeroBarDelegate extends SliverPersistentHeaderDelegate {
  final DetailHeroBar bar;
  final double topInset;

  const _DetailHeroBarDelegate({required this.bar, required this.topInset});

  @override
  double get maxExtent => topInset + DetailHeroBar._height;

  @override
  double get minExtent => maxExtent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    const onDark = AppColors.fgInverse;
    final fill = (shrinkOffset / DetailHeroBar._fillDistance).clamp(0.0, 1.0);
    final onBack = bar.onBack;
    final actionIcon = bar.actionIcon;
    final actionLabel = bar.actionLabel;
    final onAction = bar.onAction;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Clear at rest, where the header's own gradient shows through without a seam.
        Opacity(
          opacity: fill,
          child: CustomPaint(painter: bar.painter),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(bar.gutter, topInset, bar.gutter, 0),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: bar.maxContentWidth),
              child: Row(
                children: [
                  if (onBack != null) ...[
                    HeroIconButton(
                      icon: AssetIcons.arrowLeft,
                      iconSize: UISpace.space5 + UISpace.space0,
                      label: MaterialLocalizations.of(context).backButtonTooltip,
                      onTap: onBack,
                    ),
                    const SizedBox(width: UISpace.space2Half),
                  ],
                  Expanded(
                    // FittedBox only shrinks the two lines at very large text sizes; the width cap
                    // still lets a long title ellipsize.
                    child: LayoutBuilder(
                      builder: (context, constraints) => FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TitleSmall(bar.title, color: onDark, maxLines: 1, overflow: TextOverflow.ellipsis),
                              Caption(bar.subtitle, color: onDark.withValues(alpha: 0.8), maxLines: 1),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (actionIcon != null && actionLabel != null && onAction != null) ...[
                    const SizedBox(width: UISpace.space2Half),
                    HeroIconButton(
                      icon: actionIcon,
                      iconSize: UISpace.iconS,
                      label: actionLabel,
                      onTap: onAction,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  bool shouldRebuild(_DetailHeroBarDelegate oldDelegate) => true;
}

/// A round, translucent button on the header gradient.
class HeroIconButton extends StatelessWidget {
  final String icon;
  final double iconSize;
  final String label;
  final VoidCallback onTap;

  const HeroIconButton({
    super.key,
    required this.icon,
    required this.iconSize,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const onDark = AppColors.fgInverse;

    return Semantics(
      button: true,
      label: label,
      child: DashboardPressable(
        onTap: onTap,
        child: Container(
          width: DetailHeroBar.buttonSize,
          height: DetailHeroBar.buttonSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: onDark.withValues(alpha: 0.14), shape: BoxShape.circle),
          child: AssetSvgWidget(url: icon, width: iconSize, height: iconSize, color: onDark),
        ),
      ),
    );
  }
}
