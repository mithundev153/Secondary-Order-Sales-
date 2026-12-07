import 'package:flutter/widgets.dart';
import 'package:secondary_sales/core/presentation/smart/loading_widgets/shimmer_loading.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A row of small figures in outline, each a label, a value and a caption: run rate / need a day
/// / projection, or any strip of mini stats. Place inside a [ShimmerLoading] to animate.
class SkeletonStatRow extends StatelessWidget {
  final int count;

  const SkeletonStatRow({super.key, this.count = 3});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: UISpace.space4),
          const Expanded(child: SkeletonStat()),
        ],
      ],
    );
  }
}

/// One figure in outline: a short label, the value, and a caption under it.
class SkeletonStat extends StatelessWidget {
  const SkeletonStat({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FractionallySizedBox(widthFactor: 0.55, child: ShimmerBox.line(height: UISpace.space2)),
        SizedBox(height: UISpace.space2),
        FractionallySizedBox(widthFactor: 0.85, child: ShimmerBox.line(height: UISpace.space4)),
        SizedBox(height: UISpace.space2),
        FractionallySizedBox(widthFactor: 0.45, child: ShimmerBox.line(height: UISpace.space2)),
      ],
    );
  }
}
