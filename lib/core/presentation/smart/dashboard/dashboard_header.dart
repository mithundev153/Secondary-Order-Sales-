import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_avatar.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_header_gradient.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_offline_banner.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_profile_row.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_segmented_control.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/brand_watermark.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// The heights a [DashboardHeader] is built from. Its [DashboardHeaderBand] takes the same
/// layout, so the gradient carries on below the header without a seam.
class DashboardHeaderLayout {
  /// How far the gradient continues below the header, behind the top of the first card.
  final double overlap;

  /// Whether the offline notice shows under the profile row.
  final bool offline;

  /// Fixed gap between the profile row and the collapsing part.
  final double collapsibleGap;

  /// Height of the header's own collapsible part (a check-in card, a title row); 0 for none.
  final double collapsibleHeight;

  /// Whether the period tabs and the date line sit under the collapsing part.
  final bool hasPeriods;

  /// Fixed gap between the collapsing part and the period tabs.
  final double periodsGap;

  /// From the bottom of the status bar to the top of the brand watermark. By default it sits
  /// behind the profile row and the period tabs; a taller header, with a card in its collapsible
  /// part, can move it down and widen it to sit centred on the header.
  final double watermarkTop;
  final double watermarkWidth;

  const DashboardHeaderLayout({
    required this.overlap,
    this.offline = false,
    this.collapsibleGap = 0,
    this.collapsibleHeight = 0,
    this.hasPeriods = true,
    this.periodsGap = UISpace.space3,
    this.watermarkTop = BrandWatermark.headerTop,
    this.watermarkWidth = BrandWatermark.headerWidth,
  });

  // Fixed row heights keep the sliver's extents exact; the rows scale their text down rather
  // than overflow at very large text sizes.
  static const double _profileHeight = UISpace.space16;
  static const double _selectorHeight = UISpace.space10 + UISpace.space1;
  static const double _periodTextHeight = UISpace.space4;

  /// The offline notice and the gap above it.
  static const double _offlineHeight = UISpace.space1 + DashboardOfflineBanner.height;

  /// Gap under the last row, down to the first card: full at rest, tighter once pinned.
  static const double _bottomGap = UISpace.space4;
  static const double _pinnedBottomGap = UISpace.space2Half;

  /// The offline notice and the collapsible part — what collapses away on scroll.
  double get _collapsingHeight => (offline ? _offlineHeight : 0) + collapsibleHeight;

  double get _periodsHeight => hasPeriods ? periodsGap + _selectorHeight + UISpace.space2 + _periodTextHeight : 0;

  /// Total height the header loses on scroll: the collapsing part and the trimmed bottom gap.
  double get _collapseRange => _collapsingHeight + _bottomGap - _pinnedBottomGap;

  double _expandedHeight(double topInset) =>
      topInset + _profileHeight + collapsibleGap + _collapsingHeight + _periodsHeight + _bottomGap;
}

/// The period tabs of a [DashboardHeader] and the date line under them.
class DashboardHeaderPeriods {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  /// The period's dates, e.g. "Month to date · 01 Oct – 13 Oct 2026".
  final String text;

  /// When the data is from, at the end of the date line, e.g. "Updated 9:14 AM".
  final String? stamp;

  const DashboardHeaderPeriods({
    required this.labels,
    required this.selected,
    required this.onSelected,
    required this.text,
    this.stamp,
  });
}

/// Blue gradient header of a dashboard, as a pinned sliver for a [CustomScrollView]: who is
/// signed in, the offline notice, an optional [collapsible] part and the [periods] tabs. The
/// profile row and the period tabs stay on screen; the offline notice and the collapsible part
/// collapse away on scroll, and a loading bar rides in the gap under it all.
///
/// The gradient continues [DashboardHeaderLayout.overlap] below the header; put a
/// [DashboardHeaderBand] with the same [layout] behind the first card so the card sits on it, as
/// [DashboardScrollView] does.
class DashboardHeader extends StatelessWidget {
  final DashboardHeaderLayout layout;
  final String name;
  final String subtitle;

  /// Opens the side menu from the avatar; without it the avatar is only a picture.
  final VoidCallback? onAvatarTap;
  final String? avatarSemanticLabel;
  final DashboardAvatarShape avatarShape;

  /// Takes the avatar's place, e.g. a back button on a screen pushed on its own.
  final Widget? leading;

  /// Round buttons at the end of the profile row, e.g. [DashboardHeaderIcon] and the bell.
  final List<Widget> actions;

  /// Shown while [DashboardHeaderLayout.offline].
  final String? offlineText;

  /// Laid out [DashboardHeaderLayout.collapsibleHeight] tall under the offline notice.
  final Widget? collapsible;

  /// Shown when [DashboardHeaderLayout.hasPeriods].
  final DashboardHeaderPeriods? periods;
  final bool isLoading;

  const DashboardHeader({
    super.key,
    required this.layout,
    required this.name,
    required this.subtitle,
    this.onAvatarTap,
    this.avatarSemanticLabel,
    this.avatarShape = DashboardAvatarShape.roundedSquare,
    this.leading,
    this.actions = const [],
    this.offlineText,
    this.collapsible,
    this.periods,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    // The layout sets the sliver's extents, so it has to describe what is shown.
    assert(layout.offline == (offlineText != null), 'offlineText is shown exactly when layout.offline');
    assert((layout.collapsibleHeight > 0) == (collapsible != null), 'a collapsible needs its height in layout');
    assert(layout.hasPeriods == (periods != null), 'periods are shown exactly when layout.hasPeriods');
    return SliverPersistentHeader(
      pinned: true,
      delegate: _HeaderDelegate(header: this, topInset: MediaQuery.paddingOf(context).top),
    );
  }
}

/// Continuation of a [DashboardHeader]'s gradient below it, for the first card to overlap.
class DashboardHeaderBand extends StatelessWidget {
  final DashboardHeaderLayout layout;

  const DashboardHeaderBand({super.key, required this.layout});

  @override
  Widget build(BuildContext context) {
    final fullHeight = layout._expandedHeight(MediaQuery.paddingOf(context).top) + layout.overlap;
    return SizedBox(
      height: layout.overlap,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.bottomCenter,
          minHeight: fullHeight,
          maxHeight: fullHeight,
          child: DashboardHeaderGradient(
            watermark: BrandWatermark.header(top: layout.watermarkTop, width: layout.watermarkWidth),
          ),
        ),
      ),
    );
  }
}

class _HeaderDelegate extends SliverPersistentHeaderDelegate {
  final DashboardHeader header;
  final double topInset;

  const _HeaderDelegate({required this.header, required this.topInset});

  DashboardHeaderLayout get _layout => header.layout;

  @override
  double get maxExtent => _layout._expandedHeight(topInset);

  @override
  double get minExtent => maxExtent - _layout._collapseRange;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    const onDark = AppColors.fgInverse;
    final layout = _layout;
    final range = layout._collapseRange;
    final collapsed = shrinkOffset.clamp(0.0, range);
    // The collapsing part and the bottom gap shrink together, so their sum always matches the
    // extent.
    final progress = range > 0 ? collapsed / range : 0.0;
    final collapsing = layout._collapsingHeight;
    final remaining = collapsing * (1 - progress);
    final bottomGap =
        DashboardHeaderLayout._bottomGap -
        (DashboardHeaderLayout._bottomGap - DashboardHeaderLayout._pinnedBottomGap) * progress;
    final offlineText = header.offlineText;
    final collapsible = header.collapsible;
    final periods = header.periods;

    return ClipRect(
      child: Stack(
        children: [
          // The gradient scrolls with the content while the header collapses, so it meets the
          // band under the header without a seam.
          Positioned(
            top: -collapsed,
            left: 0,
            right: 0,
            height: maxExtent + layout.overlap,
            child: DashboardHeaderGradient(
              watermark: BrandWatermark.header(top: layout.watermarkTop, width: layout.watermarkWidth),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(UISpace.paddingM, topInset, UISpace.paddingM, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: DashboardHeaderLayout._profileHeight,
                  child: _ProfileRow(header: header),
                ),
                if (layout.collapsibleGap > 0) SizedBox(height: layout.collapsibleGap),
                if (collapsing > 0)
                  SizedBox(
                    height: remaining,
                    // Clips the top as it slides away, but leaves room below and to the sides for
                    // a card's shadow, which the period tabs then paint over.
                    child: ClipRect(
                      clipper: const _OpenBelowClipper(extent: UISpace.space8),
                      child: OverflowBox(
                        alignment: Alignment.bottomCenter,
                        minHeight: collapsing,
                        maxHeight: collapsing,
                        child: Opacity(
                          opacity: remaining / collapsing,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (offlineText != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: UISpace.space1),
                                  child: DashboardOfflineBanner(text: offlineText),
                                ),
                              if (collapsible != null) SizedBox(height: layout.collapsibleHeight, child: collapsible),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                if (periods != null) ...[
                  SizedBox(height: layout.periodsGap),
                  SizedBox(
                    height: DashboardHeaderLayout._selectorHeight,
                    child: DashboardSegmentedControl(
                      style: DashboardSegmentedStyle.onBrand,
                      labels: periods.labels,
                      selected: periods.selected,
                      onSelected: periods.onSelected,
                    ),
                  ),
                  const SizedBox(height: UISpace.space2),
                  SizedBox(
                    height: DashboardHeaderLayout._periodTextHeight,
                    child: _PeriodLine(periods: periods),
                  ),
                ],
                // The loading bar rides in the gap above the first card.
                SizedBox(
                  height: bottomGap,
                  child: Center(
                    child: SizedBox(
                      height: UISpace.space0,
                      child: header.isLoading
                          ? LinearProgressIndicator(
                              backgroundColor: onDark.withValues(alpha: 0.14),
                              color: onDark,
                              borderRadius: UIRadius.pill,
                            )
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_HeaderDelegate oldDelegate) => true;
}

/// Who is signed in, beside the avatar (or [DashboardHeader.leading]), and the round actions.
class _ProfileRow extends StatelessWidget {
  final DashboardHeader header;

  const _ProfileRow({required this.header});

  @override
  Widget build(BuildContext context) => DashboardProfileRow(
    name: header.name,
    avatarShape: header.avatarShape,
    onAvatarTap: header.onAvatarTap,
    avatarSemanticLabel: header.avatarSemanticLabel,
    leading: header.leading,
    title: header.name,
    subtitle: header.subtitle,
    actions: header.actions,
  );
}

/// The period's dates, and when the data is from at the far end.
class _PeriodLine extends StatelessWidget {
  final DashboardHeaderPeriods periods;

  const _PeriodLine({required this.periods});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.fgInverse.withValues(alpha: 0.85);
    final stamp = periods.stamp;
    return Row(
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Caption(periods.text, color: color, maxLines: 1),
          ),
        ),
        if (stamp != null) ...[
          const SizedBox(width: UISpace.space2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Caption(stamp, color: color, maxLines: 1),
          ),
        ],
      ],
    );
  }
}

/// Clips only the top edge, leaving [extent] of room below and to the sides.
class _OpenBelowClipper extends CustomClipper<Rect> {
  final double extent;

  const _OpenBelowClipper({required this.extent});

  @override
  Rect getClip(Size size) => Rect.fromLTRB(-extent, 0, size.width + extent, size.height + extent);

  @override
  bool shouldReclip(_OpenBelowClipper oldClipper) => oldClipper.extent != extent;
}
