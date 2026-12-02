import 'package:flutter/material.dart';

/// ==========================================================
/// SPACING DESIGN SYSTEM
/// 4px Base System
///
/// `spaceN` is the SamPulse design system's `space-N`; `space0` is its `space-0-5`.
/// ==========================================================
class UISpace {
  UISpace._();

  /// Base = 4

  /// 1px gaps between tightly stacked lines.
  static const double hairline = 1.0;

  /// Icon-to-badge nudges, chip inner gaps.
  static const double space0 = 2.0;

  /// Gap between icon and caption, tight stacks.
  static const double space1 = 4.0;

  /// Half steps (1.5, 2.5 and 3.5 × 4) for the tighter rhythm inside dense cards.
  static const double space1Half = 6.0;

  /// Gap between icon and label in buttons; chip padding.
  static const double space2 = 8.0;
  static const double space2Half = 10.0;

  /// List-row vertical padding; gap between cards in a list.
  static const double space3 = 12.0;
  static const double space3Half = 14.0;

  /// Screen side gutter; card padding; default stack gap.
  static const double space4 = 16.0;

  /// Dialog and sheet padding.
  static const double space5 = 20.0;

  /// Gap between screen sections.
  static const double space6 = 24.0;

  /// Empty-state and onboarding vertical rhythm.
  static const double space8 = 32.0;

  /// Large separations above primary actions.
  static const double space10 = 40.0;

  /// Top padding of empty states.
  static const double space12 = 48.0;

  /// Bottom clearance above the bottom navigation.
  static const double space16 = 64.0;
  static const double space20 = 80.0;
  static const double space24 = 96.0;

  /// ==========================================================
  /// SIZES
  /// Fixed component and icon sizes from the design system.
  /// ==========================================================

  /// Minimum hit area for any tappable element.
  static const double touchMin = 48.0;

  /// Default button and input height.
  static const double controlMd = 48.0;

  /// Compact buttons inside cards and rows; the row keeps the 48px hit area.
  static const double controlSm = 36.0;

  /// Top app bar height.
  static const double appBarHeight = 56.0;

  /// Bottom navigation height, before the safe-area inset.
  static const double bottomNavHeight = 64.0;

  /// Icons in chips and captions.
  static const double iconSm = 16.0;

  /// Icons in buttons, inputs and list rows.
  static const double iconMd = 20.0;

  /// Icons in the app bar and bottom navigation.
  static const double iconLg = 24.0;

  /// Empty-state illustrations.
  static const double iconXl = 48.0;

  /// iconXs, iconS, iconM and iconL predate the design system: keep them on older screens, use the
  /// icon sizes above on new ones.
  static const double iconXs = 14.0;
  static const double iconS = 20.0;
  static const double iconM = 28.0;
  static const double iconL = 40.0;

  static const double paddingS = 12.0;
  static const double paddingM = 16.0;
  static const double paddingL = 20.0;
}

/// ==========================================================
/// RADIUS DESIGN SYSTEM
///
/// xs/sm/md/lg/xl are the design system's `radius-*` scale: 4 · 8 · 12 · 16 · 24, plus pill.
/// ==========================================================
class UIRadius {
  UIRadius._();

  static const double radiusXs = 4.0;
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;
  static const double radiusPill = 9999;

  /// Off-scale radii that predate the design system (the v2 dashboard and its panels). Keep them where
  /// they are used; new screens take the scale above.
  static const double radiusXsPlus = 3.0;
  static const double radiusMdPlus = 10.0;
  static const double radiusLgPlus = 14.0;
  static const double radiusXlPlus = 18.0;
  static const double radiusXxl = 20.0;
  static const double radiusXxlPlus = 22.0;
  static const double radiusXxxl = 24.0;

  /// Square corners
  static const BorderRadius none = BorderRadius.zero;

  /// Count badges on icons, progress bars
  static const BorderRadius xs = BorderRadius.all(Radius.circular(radiusXs));

  /// Chips, compact buttons, thumbnails
  static const BorderRadius sm = BorderRadius.all(Radius.circular(radiusSm));

  /// Buttons, inputs, toasts, banners
  static const BorderRadius md = BorderRadius.all(Radius.circular(radiusMd));

  /// Cards and dialogs
  static const BorderRadius lg = BorderRadius.all(Radius.circular(radiusLg));

  /// Large panels; a bottom sheet rounds its top only, with [sheetTop]
  static const BorderRadius xl = BorderRadius.all(Radius.circular(radiusXl));

  /// Checkboxes: radius sm inset by the 2px outline
  static const BorderRadius checkbox = BorderRadius.all(Radius.circular(6));

  /// Off-scale sizes, see the doubles above.

  /// Legend swatches
  static const BorderRadius xsPlus = BorderRadius.all(Radius.circular(radiusXsPlus));

  /// Segmented-control options / Stat chips
  static const BorderRadius mdPlus = BorderRadius.all(Radius.circular(radiusMdPlus));

  /// Inset panels / Segmented-control tracks
  static const BorderRadius lgPlus = BorderRadius.all(Radius.circular(radiusLgPlus));

  /// Panels on a coloured header
  static const BorderRadius xlPlus = BorderRadius.all(Radius.circular(radiusXlPlus));

  /// Dashboard section cards
  static const BorderRadius xxl = BorderRadius.all(Radius.circular(radiusXxl));

  /// Floating navigation bar
  static const BorderRadius xxlPlus = BorderRadius.all(Radius.circular(radiusXxlPlus));

  /// Hero card overlapping a photo header
  static const BorderRadius xxxl = BorderRadius.all(Radius.circular(radiusXxxl));

  /// Bottom sheets: rounded top corners only
  static const BorderRadius sheetTop = BorderRadius.vertical(top: Radius.circular(radiusXl));

  /// Badges / Pills
  static const BorderRadius pill = BorderRadius.all(Radius.circular(radiusPill));
}
