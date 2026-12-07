import 'package:flutter/widgets.dart';
import 'package:secondary_sales/core/presentation/smart/loading_widgets/shimmer_loading.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// What sits at the start of a [SkeletonListTile].
enum SkeletonLeading { none, circle, square }

/// A list row in outline: an optional avatar or icon well, a title over a subtitle, a value at
/// the end, and optionally a footer of a tag and a short line. Covers most rows in the app — a
/// product, an outlet, a dealer, an order. Place inside a [ShimmerLoading] to animate.
class SkeletonListTile extends StatelessWidget {
  final SkeletonLeading leading;
  final bool trailing;
  final bool footer;

  const SkeletonListTile({
    super.key,
    this.leading = SkeletonLeading.square,
    this.trailing = true,
    this.footer = false,
  });

  static const double _leadingSize = UISpace.space10;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            switch (leading) {
              SkeletonLeading.none => const SizedBox.shrink(),
              SkeletonLeading.circle => const ShimmerBox.circle(size: _leadingSize),
              SkeletonLeading.square => const ShimmerBox(
                width: _leadingSize,
                height: _leadingSize,
                borderRadius: UIRadius.md,
              ),
            },
            if (leading != SkeletonLeading.none) const SizedBox(width: UISpace.space3),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FractionallySizedBox(widthFactor: 0.72, child: ShimmerBox.line(height: UISpace.space3)),
                  SizedBox(height: UISpace.space2),
                  FractionallySizedBox(widthFactor: 0.46, child: ShimmerBox.line(height: UISpace.space2Half)),
                ],
              ),
            ),
            if (trailing) ...[
              const SizedBox(width: UISpace.space3),
              const ShimmerBox.line(width: UISpace.space16, height: UISpace.space3),
            ],
          ],
        ),
        if (footer) ...[
          const SizedBox(height: UISpace.space3),
          const Row(
            children: [
              ShimmerBox.pill(width: UISpace.space16 + UISpace.space4, height: UISpace.space5),
              SizedBox(width: UISpace.space2),
              Expanded(
                child: FractionallySizedBox(
                  widthFactor: 0.5,
                  alignment: Alignment.centerLeft,
                  child: ShimmerBox.line(height: UISpace.space2Half),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
