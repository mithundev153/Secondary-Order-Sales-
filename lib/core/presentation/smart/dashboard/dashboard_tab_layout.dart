import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_header_gradient.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_offline_banner.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_profile_row.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tab_header.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/brand_watermark.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/presentation/smart/texts/headline.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A role dashboard's list tab: the [header]'s gradient over the [body], which sits on a rounded
/// sheet at the foot of the header.
///
/// As on the stock tab, only the profile row stays: the offline notice, the title and the
/// header's bottom row collapse away as the body's list scrolls, giving the list the screen, and
/// come back on the way up. The body's vertical lists drive it through the primary scroll
/// controller, so they must not take a [ScrollController] of their own.
///
/// The sheet's rounded top already leaves room above the body, so the body's content can start
/// flush with it.
class DashboardTabLayout extends StatelessWidget {
  final DashboardTabHeader header;
  final Widget body;

  /// The sheet the body sits on: the page's grey by default, or white for a body that opens
  /// with a white band, such as a date strip, so the band runs up into the rounded top.
  final Color sheetColor;

  const DashboardTabLayout({super.key, required this.header, required this.body, this.sheetColor = AppColors.bg});

  /// The profile row, as on the home header.
  static const double _profileHeight = UISpace.space16;

  /// Gap under the profile row, where the loading bar rides.
  static const double _pinnedGap = UISpace.space2Half;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final pinnedHeight = topInset + _profileHeight + _pinnedGap;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: AppColors.bg,
        child: Column(
          children: [
            // Above the scroll view rather than pinned inside it, so the list can never slide
            // under it: what scrolls stops at its foot.
            SizedBox(
              height: pinnedHeight,
              child: _PinnedRow(header: header, topInset: topInset),
            ),
            Expanded(
              // The sheet's colour, so the seam between the sheet's rounded top and the body
              // shows the sheet rather than the page grey.
              child: ColoredBox(
                color: sheetColor,
                child: NestedScrollView(
                  headerSliverBuilder: (context, _) => [
                    SliverToBoxAdapter(
                      child: _Collapsible(header: header, top: pinnedHeight, sheetColor: sheetColor),
                    ),
                  ],
                  // The status bar is the pinned row's to clear, not the body's lists'.
                  body: MediaQuery.removePadding(context: context, removeTop: true, child: body),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The profile row and the loading bar, pinned at the top.
class _PinnedRow extends StatelessWidget {
  final DashboardTabHeader header;
  final double topInset;

  const _PinnedRow({required this.header, required this.topInset});

  @override
  Widget build(BuildContext context) {
    const onDark = AppColors.fgInverse;

    return ClipRect(
      child: Stack(
        children: [
          const Positioned.fill(child: _GradientWindow(top: 0)),
          Padding(
            padding: EdgeInsets.fromLTRB(UISpace.paddingM, topInset, UISpace.paddingM, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: DashboardTabLayout._profileHeight,
                  child: DashboardProfileRow(
                    name: header.name,
                    avatarShape: header.avatarShape,
                    onAvatarTap: header.onAvatarTap,
                    avatarSemanticLabel: header.avatarSemanticLabel,
                    title: header.name,
                    subtitle: header.subtitle,
                    actions: header.actions,
                  ),
                ),
                SizedBox(
                  height: DashboardTabLayout._pinnedGap,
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
}

/// Everything under the profile row: the offline notice, the title with its badge and the bottom
/// row, then the sheet's rounded top. It scrolls away under the pinned row.
class _Collapsible extends StatelessWidget {
  final DashboardTabHeader header;

  /// Where it starts in the header, so its gradient carries on from the pinned row's.
  final double top;
  final Color sheetColor;

  const _Collapsible({required this.header, required this.top, required this.sheetColor});

  static const double _titleHeight = UISpace.space8 + UISpace.space1;

  /// Gap under the bottom row, above the sheet.
  static const double _bottomGap = UISpace.space4;

  /// The sheet's rounded top, on the gradient: as tall as a list's side gutter, so a list that
  /// starts flush under it sits as far from the top as from the sides. Its corners curve by the
  /// same amount, so the curve ends exactly where the body starts — no notch of sheet colour at
  /// the corners.
  static const double _sheetTop = UISpace.space4;

  @override
  Widget build(BuildContext context) {
    const onDark = AppColors.fgInverse;
    final offline = header.offlineText;
    final badge = header.badge;
    final below = header.bottom;

    return Stack(
      children: [
        // Stops a hairline short of the foot: the sheet's corners have all but met the edge there,
        // and a gradient reaching the foot itself bleeds through as a thin line whenever the foot
        // lands between physical pixels (the gradient's clip is hard-edged, the sheet's is not).
        Positioned.fill(
          bottom: UISpace.hairline,
          child: _GradientWindow(top: top),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: UISpace.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (offline != null) ...[
                    DashboardOfflineBanner(text: offline),
                    const SizedBox(height: UISpace.space2),
                  ],
                  SizedBox(
                    height: _titleHeight,
                    child: Row(
                      children: [
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Semantics(
                              header: true,
                              child: TitleLarge(header.title, color: onDark, maxLines: 1),
                            ),
                          ),
                        ),
                        if (badge != null) ...[
                          const SizedBox(width: UISpace.space2),
                          _Badge(text: badge),
                        ],
                      ],
                    ),
                  ),
                  if (below != null) ...[
                    const SizedBox(height: UISpace.space3),
                    below,
                  ],
                  const SizedBox(height: _bottomGap),
                ],
              ),
            ),
            // As tall as its corner radius, so the curve ends cleanly where the body starts.
            DecoratedBox(
              decoration: BoxDecoration(
                color: sheetColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(_sheetTop)),
              ),
              child: const SizedBox(height: _sheetTop),
            ),
          ],
        ),
      ],
    );
  }
}

/// A window onto the header's one gradient and watermark, [top] down from the top of the header.
/// The pinned row and the part that collapses each show their own stretch of the same picture,
/// so the two meet without a seam.
class _GradientWindow extends StatelessWidget {
  final double top;

  const _GradientWindow({required this.top});

  /// How far below the status bar the picture reaches; taller than any header, so every window
  /// sees the same gradient.
  static const double _reach = UISpace.space24 * 4;

  @override
  Widget build(BuildContext context) {
    final picture = MediaQuery.paddingOf(context).top + _reach;

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = math.max(picture, top + constraints.maxHeight);
        return ClipRect(
          child: OverflowBox(
            alignment: Alignment.topCenter,
            minHeight: height,
            maxHeight: height,
            child: Transform.translate(
              offset: Offset(0, -top),
              child: DashboardHeaderGradient(watermark: BrandWatermark.header()),
            ),
          ),
        );
      },
    );
  }
}

/// A translucent pill on the gradient, beside the title.
class _Badge extends StatelessWidget {
  final String text;

  const _Badge({required this.text});

  @override
  Widget build(BuildContext context) {
    const onDark = AppColors.fgInverse;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space2Half, vertical: UISpace.space1),
      decoration: BoxDecoration(
        color: onDark.withValues(alpha: 0.18),
        borderRadius: UIRadius.pill,
        border: Border.all(color: onDark.withValues(alpha: 0.24)),
      ),
      child: CaptionBold(text, color: onDark, maxLines: 1),
    );
  }
}
