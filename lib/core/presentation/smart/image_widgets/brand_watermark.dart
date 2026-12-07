import 'package:flutter/material.dart';
import 'package:secondary_sales/core/utils/asset_images.dart';

/// The brand mark as a faint watermark on a gradient header, bleeding off its top-right corner
/// behind the content. Fills its parent and takes no space of its own, so a header lays out exactly
/// as it would without it; it ignores touches and screen readers.
///
/// Measured from the top of the screen, under the status bar, so a header that runs up behind the
/// status bar places it the same as one that starts below.
class BrandWatermark extends StatelessWidget {
  /// For a full-width header: the dashboard header and a detail page's hero.
  /// The share of the mark off the right edge stays the same at any [width].
  const BrandWatermark.header({super.key, this.top = headerTop, this.width = headerWidth})
    : bleed = width * _headerBleed / headerWidth;

  /// For the side menu's header, behind the profile details.
  const BrandWatermark.drawer({super.key}) : width = _drawerWidth, bleed = _drawerBleed, top = _drawerTop;

  final double width;

  /// How far the mark runs off the right edge.
  final double bleed;

  /// From the bottom of the status bar to the top of the mark.
  final double top;

  /// Where [BrandWatermark.header] sits by default: just above the header's first row.
  static const double headerTop = -10;

  /// How wide [BrandWatermark.header] is by default.
  static const double headerWidth = 340;

  static const double _headerBleed = 110;
  static const double _drawerWidth = 240;
  static const double _drawerBleed = 70;
  static const double _drawerTop = 60;

  /// Faint enough that white text and controls over it keep their contrast.
  static const _opacity = AlwaysStoppedAnimation<double>(0.14);

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              top: MediaQuery.paddingOf(context).top + top,
              right: -bleed,
              child: Image.asset(AssetImages.logoMark, width: width, fit: BoxFit.contain, opacity: _opacity),
            ),
          ],
        ),
      ),
    );
  }
}
