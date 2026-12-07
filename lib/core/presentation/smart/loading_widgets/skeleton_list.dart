import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/loading_widgets/shimmer_loading.dart';
import 'package:secondary_sales/core/presentation/smart/loading_widgets/skeleton_list_tile.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/theme/app_shadows.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A list page's first load in outline: [itemCount] white cards, each holding [item] — a
/// [SkeletonListTile] unless you pass your own. Use it in place of a spinner wherever a list of
/// cards is on its way.
class SkeletonList extends StatelessWidget {
  final int itemCount;
  final Widget item;
  final EdgeInsetsGeometry padding;
  final double spacing;

  const SkeletonList({
    super.key,
    this.itemCount = 6,
    this.item = const SkeletonListTile(),
    this.padding = const EdgeInsets.all(UISpace.paddingM),
    this.spacing = UISpace.space2,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      child: ListView.separated(
        // Nothing to scroll to yet; it gives way to the real list.
        physics: const NeverScrollableScrollPhysics(),
        padding: padding,
        itemCount: itemCount,
        separatorBuilder: (_, _) => SizedBox(height: spacing),
        itemBuilder: (_, _) => SkeletonListCard(child: item),
      ),
    );
  }
}

/// One white card around a list row's outline, in the chrome list cards use. Place inside a
/// [ShimmerLoading] to animate — or use it on its own as a "loading more" row at a list's end,
/// where it brings its own.
class SkeletonListCard extends StatelessWidget {
  final Widget child;

  const SkeletonListCard({super.key, this.child = const SkeletonListTile()});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(UISpace.space3),
      decoration: const BoxDecoration(
        color: AppColors.bgDefault,
        borderRadius: UIRadius.lg,
        boxShadow: AppShadows.shadow1,
      ),
      child: ShimmerLoading(child: child),
    );
  }
}
