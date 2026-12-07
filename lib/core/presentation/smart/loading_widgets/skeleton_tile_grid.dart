import 'package:flutter/widgets.dart';
import 'package:secondary_sales/core/presentation/smart/loading_widgets/shimmer_loading.dart';
import 'package:secondary_sales/core/presentation/smart/loading_widgets/skeleton_stat_row.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// KPI tiles in outline: [count] soft rounded tiles, [columns] to a row, each holding a label, a
/// value and a caption. Place inside a [ShimmerLoading] to animate.
class SkeletonTileGrid extends StatelessWidget {
  final int count;
  final int columns;
  final double spacing;

  const SkeletonTileGrid({super.key, this.count = 4, this.columns = 2, this.spacing = UISpace.space2});

  @override
  Widget build(BuildContext context) {
    final rows = (count / columns).ceil();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var row = 0; row < rows; row++) ...[
          if (row > 0) SizedBox(height: spacing),
          Row(
            children: [
              for (var column = 0; column < columns; column++) ...[
                if (column > 0) SizedBox(width: spacing),
                Expanded(
                  child: row * columns + column < count ? const SkeletonTile() : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

/// One KPI tile in outline, on the soft fill the real tiles sit on.
class SkeletonTile extends StatelessWidget {
  const SkeletonTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(UISpace.space3),
      decoration: const BoxDecoration(color: AppColors.bg, borderRadius: UIRadius.lg),
      child: const SkeletonStat(),
    );
  }
}
