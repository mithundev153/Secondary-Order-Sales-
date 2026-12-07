import 'package:flutter/widgets.dart';
import 'package:secondary_sales/core/presentation/smart/loading_widgets/shimmer_loading.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A few lines of text in outline: full-width lines with a shorter last one, the way a paragraph
/// ragged-ends. Place inside a [ShimmerLoading] to animate.
class SkeletonLines extends StatelessWidget {
  final int lines;

  /// The text's size; each line is drawn this tall.
  final double lineHeight;
  final double spacing;

  /// Width of every line but the last, as a share of the space offered.
  final double widthFactor;
  final double lastLineWidthFactor;

  const SkeletonLines({
    super.key,
    this.lines = 2,
    this.lineHeight = UISpace.space3,
    this.spacing = UISpace.space2,
    this.widthFactor = 1,
    this.lastLineWidthFactor = 0.6,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < lines; i++) ...[
          if (i > 0) SizedBox(height: spacing),
          FractionallySizedBox(
            widthFactor: i == lines - 1 && lines > 1 ? lastLineWidthFactor : widthFactor,
            child: ShimmerBox.line(height: lineHeight),
          ),
        ],
      ],
    );
  }
}
