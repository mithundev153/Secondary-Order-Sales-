import 'package:flutter/widgets.dart';
import 'package:secondary_sales/core/presentation/smart/loading_widgets/shimmer_loading.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A column chart in outline: [bars] bars of uneven height over a row of axis labels. Place
/// inside a [ShimmerLoading] to animate.
class SkeletonBarChart extends StatelessWidget {
  final int bars;
  final double height;

  const SkeletonBarChart({super.key, this.bars = 6, this.height = _defaultHeight});

  static const double _defaultHeight = UISpace.space24 + UISpace.space8;

  /// A fixed rise and fall, so the outline reads as a chart and doesn't jump between builds.
  static const List<double> _shape = [0.52, 0.7, 0.6, 0.86, 0.68, 0.4, 0.78, 0.58];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < bars; i++) ...[
                if (i > 0) const SizedBox(width: UISpace.space3),
                Expanded(
                  child: FractionallySizedBox(
                    heightFactor: _shape[i % _shape.length],
                    alignment: Alignment.bottomCenter,
                    child: const ShimmerBox(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(UIRadius.radiusXs)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: UISpace.space2),
        Row(
          children: [
            for (var i = 0; i < bars; i++) ...[
              if (i > 0) const SizedBox(width: UISpace.space3),
              const Expanded(
                child: Center(
                  child: FractionallySizedBox(widthFactor: 0.6, child: ShimmerBox.line(height: UISpace.space2)),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
