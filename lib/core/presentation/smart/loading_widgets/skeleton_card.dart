import 'package:flutter/widgets.dart';
import 'package:secondary_sales/core/presentation/smart/loading_widgets/shimmer_loading.dart';
import 'package:secondary_sales/core/presentation/smart/loading_widgets/skeleton_bar_chart.dart';
import 'package:secondary_sales/core/presentation/smart/loading_widgets/skeleton_list_tile.dart';
import 'package:secondary_sales/core/presentation/smart/loading_widgets/skeleton_stat_row.dart';
import 'package:secondary_sales/core/presentation/smart/loading_widgets/skeleton_tile_grid.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/theme/app_shadows.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A dashboard card in outline, in the same white rounded chrome as the real card, so the page
/// keeps its shape while it loads and the content fades in where its outline was.
///
/// Pick the preset closest to the card being loaded — [SkeletonCard.hero], [SkeletonCard.tiles],
/// [SkeletonCard.chart], [SkeletonCard.list] or [SkeletonCard.breakdown] — or pass your own
/// [children] built from [ShimmerBox] and the other `Skeleton*` blocks. Carries its own
/// [ShimmerLoading], and sweeps in step with every other skeleton on screen.
class SkeletonCard extends StatelessWidget {
  final List<Widget> children;

  /// Draws a title line, and a short trailing line beside it, above the body.
  final bool header;

  /// The hero variant: a shadow instead of a border, as on a card that overlaps the header.
  final bool elevated;
  final double spacing;
  final _SkeletonCardPreset _preset;

  /// How many tiles, bars or rows the preset draws.
  final int count;

  const SkeletonCard({
    super.key,
    required this.children,
    this.header = true,
    this.elevated = false,
    this.spacing = UISpace.space4,
  }) : _preset = _SkeletonCardPreset.custom,
       count = 0;

  /// A headline figure on a tinted panel with a progress meter beside it, over a row of three
  /// small figures — the card at the top of a dashboard.
  const SkeletonCard.hero({super.key})
    : _preset = _SkeletonCardPreset.hero,
      children = const [],
      header = true,
      elevated = true,
      spacing = UISpace.space3,
      count = 3;

  /// A legend over a grid of [count] KPI tiles, two to a row.
  const SkeletonCard.tiles({super.key, this.count = 4})
    : _preset = _SkeletonCardPreset.tiles,
      children = const [],
      header = true,
      elevated = false,
      spacing = UISpace.space3;

  /// A column chart of [count] bars with its legend.
  const SkeletonCard.chart({super.key, this.count = 6})
    : _preset = _SkeletonCardPreset.chart,
      children = const [],
      header = true,
      elevated = false,
      spacing = UISpace.space4;

  /// [count] list rows, each with an icon well, a title, a subtitle and a value.
  const SkeletonCard.list({super.key, this.count = 3})
    : _preset = _SkeletonCardPreset.list,
      children = const [],
      header = true,
      elevated = false,
      spacing = UISpace.space4;

  /// A split bar with its legend, then [count] labelled progress rows — a total broken down into
  /// parts, such as stock by condition or deliveries by outcome.
  const SkeletonCard.breakdown({super.key, this.count = 3})
    : _preset = _SkeletonCardPreset.breakdown,
      children = const [],
      header = true,
      elevated = false,
      spacing = UISpace.space4;

  static const double _titleWidth = UISpace.space24 + UISpace.space8;
  static const double _trailingWidth = UISpace.space16;

  List<Widget> _body() => switch (_preset) {
    _SkeletonCardPreset.custom => children,
    _SkeletonCardPreset.hero => [const _HeroPanel(), SkeletonStatRow(count: count)],
    _SkeletonCardPreset.tiles => [const _Legend(), SkeletonTileGrid(count: count)],
    _SkeletonCardPreset.chart => [SkeletonBarChart(bars: count), const _Legend()],
    _SkeletonCardPreset.list => [
      for (var i = 0; i < count; i++) const SkeletonListTile(),
    ],
    _SkeletonCardPreset.breakdown => [
      const _SplitBar(),
      for (var i = 0; i < count; i++) const _ProgressRow(),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final items = [
      if (header)
        Row(
          children: [
            const ShimmerBox.line(width: _titleWidth, height: UISpace.space3Half),
            const Spacer(),
            elevated
                ? const ShimmerBox.pill(width: _trailingWidth + UISpace.space6, height: UISpace.space6)
                : const ShimmerBox.line(width: _trailingWidth, height: UISpace.space2Half),
          ],
        ),
      ..._body(),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(UISpace.paddingM),
      decoration: BoxDecoration(
        color: AppColors.bgDefault,
        borderRadius: UIRadius.xxl,
        border: elevated ? null : Border.all(color: AppColors.borderDefault),
        boxShadow: elevated ? AppShadows.raised : null,
      ),
      child: ShimmerLoading(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) SizedBox(height: spacing),
              items[i],
            ],
          ],
        ),
      ),
    );
  }
}

enum _SkeletonCardPreset { custom, hero, tiles, chart, list, breakdown }

/// The hero's tinted panel: a label, a big figure and a caption, with a meter on the right.
class _HeroPanel extends StatelessWidget {
  const _HeroPanel();

  static const double _meterWidth = UISpace.space24 + UISpace.space8;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(UISpace.space3),
      decoration: const BoxDecoration(color: AppColors.bg, borderRadius: UIRadius.lg),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ShimmerBox.line(width: UISpace.space16, height: UISpace.space2),
                SizedBox(height: UISpace.space2),
                ShimmerBox.line(width: UISpace.space24 + UISpace.space12, height: UISpace.space6 + UISpace.space1),
                SizedBox(height: UISpace.space2),
                ShimmerBox.line(width: UISpace.space24, height: UISpace.space2Half),
              ],
            ),
          ),
          SizedBox(width: UISpace.space3),
          SizedBox(
            width: _meterWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                ShimmerBox.line(width: UISpace.space10, height: UISpace.space3),
                SizedBox(height: UISpace.space2),
                ShimmerBox.pill(height: UISpace.space2),
                SizedBox(height: UISpace.space2),
                ShimmerBox.line(width: UISpace.space20, height: UISpace.space2),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A row of short legend entries, each a swatch and a label.
class _Legend extends StatelessWidget {
  const _Legend();

  static const int _entries = 3;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < _entries; i++) ...[
          const ShimmerBox(width: UISpace.space2, height: UISpace.space2, borderRadius: UIRadius.xs),
          const SizedBox(width: UISpace.space1Half),
          const ShimmerBox.line(width: UISpace.space12, height: UISpace.space2),
          const SizedBox(width: UISpace.space4),
        ],
      ],
    );
  }
}

/// A total's split bar over a two-column legend.
class _SplitBar extends StatelessWidget {
  const _SplitBar();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ShimmerBox.pill(height: UISpace.space2Half),
        SizedBox(height: UISpace.space3),
        Row(
          children: [
            Expanded(child: SkeletonStat()),
            SizedBox(width: UISpace.space4),
            Expanded(child: SkeletonStat()),
          ],
        ),
      ],
    );
  }
}

/// A label and figure over a thin progress bar.
class _ProgressRow extends StatelessWidget {
  const _ProgressRow();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            ShimmerBox.line(width: UISpace.space24, height: UISpace.space2Half),
            Spacer(),
            ShimmerBox.line(width: UISpace.space12, height: UISpace.space2Half),
          ],
        ),
        SizedBox(height: UISpace.space2),
        ShimmerBox.pill(height: UISpace.space2),
      ],
    );
  }
}
