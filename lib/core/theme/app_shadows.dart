import 'package:flutter/material.dart';

/// shadow1, shadow2 and shadow3 are the design system's three levels. Depth is quiet: cards sit on bg
/// with a hairline border, and only floating layers cast a real shadow. The other shadows predate the
/// design system: keep them on older screens, use the three levels on new ones.
class AppShadows {
  AppShadows._();

  /// ==========================================================
  /// SHADOW / NONE
  /// No depth
  /// ==========================================================
  static const List<BoxShadow> none = [];

  /// ==========================================================
  /// SHADOW / 1
  /// Cards on bg, with a 1px borderDefault outline
  /// ==========================================================
  static const List<BoxShadow> shadow1 = [
    BoxShadow(
      color: Color(0x0F14171C), // 6%
      blurRadius: 2,
      offset: Offset(0, 1),
      spreadRadius: 0,
    ),
  ];

  /// ==========================================================
  /// SHADOW / 2
  /// Sticky bars, FAB, toasts
  /// ==========================================================
  static const List<BoxShadow> shadow2 = [
    BoxShadow(
      color: Color(0x1A14171C), // 10%
      blurRadius: 12,
      offset: Offset(0, 4),
      spreadRadius: 0,
    ),
  ];

  /// ==========================================================
  /// SHADOW / 3
  /// Dialogs and bottom sheets
  /// ==========================================================
  static const List<BoxShadow> shadow3 = [
    BoxShadow(
      color: Color(0x2E14171C), // 18%
      blurRadius: 32,
      offset: Offset(0, 12),
      spreadRadius: 0,
    ),
  ];

  /// ==========================================================
  /// SHADOW / XS
  /// Subtle depth
  /// ==========================================================
  static const List<BoxShadow> xs = [
    BoxShadow(
      color: Color(0x14000000), // 8%
      blurRadius: 2,
      offset: Offset(0, 1),
      spreadRadius: 0,
    ),
  ];

  /// ==========================================================
  /// SHADOW / SM
  /// Cards
  /// ==========================================================
  static const List<BoxShadow> sm = [
    BoxShadow(
      color: Color(0x0A14171C), // 4%
      blurRadius: 2,
      offset: Offset(0, 1),
      spreadRadius: 0,
    ),

    BoxShadow(
      color: Color(0x1414171C), // 8%
      blurRadius: 3,
      offset: Offset(0, 1),
      spreadRadius: 0,
    ),
  ];

  /// ==========================================================
  /// SHADOW / MD
  /// Hover states
  /// ==========================================================
  static const List<BoxShadow> md = [
    BoxShadow(
      color: Color(0x0A14171C), // 4%
      blurRadius: 4,
      offset: Offset(0, 2),
      spreadRadius: 0,
    ),

    BoxShadow(
      color: Color(0x1414171C), // 8%
      blurRadius: 8,
      offset: Offset(0, 4),
      spreadRadius: 0,
    ),
  ];

  /// ==========================================================
  /// SHADOW / LG
  /// Popovers / menus
  /// ==========================================================
  static const List<BoxShadow> lg = [
    BoxShadow(
      color: Color(0x0A14171C), // 4%
      blurRadius: 8,
      offset: Offset(0, 4),
      spreadRadius: 0,
    ),

    BoxShadow(
      color: Color(0x1414171C), // 8%
      blurRadius: 24,
      offset: Offset(0, 12),
      spreadRadius: 0,
    ),
  ];

  /// ==========================================================
  /// SHADOW / XL
  /// Modals / dialogs
  /// ==========================================================
  static const List<BoxShadow> xl = [
    BoxShadow(
      color: Color(0x0F14171C), // 6%
      blurRadius: 16,
      offset: Offset(0, 8),
      spreadRadius: 0,
    ),

    BoxShadow(
      color: Color(0x1F14171C), // 12%
      blurRadius: 40,
      offset: Offset(0, 20),
      spreadRadius: 0,
    ),
  ];

  /// ==========================================================
  /// SHADOW / BRAND
  /// CTA buttons only
  /// ==========================================================
  static const List<BoxShadow> brand = [
    BoxShadow(
      color: Color(0x400A3C87), // 25%
      blurRadius: 20,
      offset: Offset(0, 8),
      spreadRadius: 0,
    ),
  ];

  /// ==========================================================
  /// SHADOW / DANGER
  /// Destructive CTA buttons only
  /// ==========================================================
  static const List<BoxShadow> danger = [
    BoxShadow(
      color: Color(0x47D83A3A), // danger 28%
      blurRadius: 20,
      offset: Offset(0, 8),
      spreadRadius: 0,
    ),
  ];

  /// ==========================================================
  /// SHADOW / STICKY FOOTER
  /// An action bar pinned to the bottom of the screen, cast upward
  /// ==========================================================
  static const List<BoxShadow> stickyFooter = [
    BoxShadow(
      color: Color(0x1414171C), // 8%
      blurRadius: 20,
      offset: Offset(0, -6),
      spreadRadius: 0,
    ),
  ];

  /// ==========================================================
  /// SHADOW / ON BRAND
  /// Panels sitting on the brand gradient
  /// ==========================================================
  static const List<BoxShadow> onBrand = [
    BoxShadow(
      color: Color(0x47002348), // brand900 28%
      blurRadius: 20,
      offset: Offset(0, 8),
      spreadRadius: 0,
    ),
  ];

  /// ==========================================================
  /// SHADOW / RAISED
  /// A card lifted over a coloured header band. Same as shadow2.
  /// ==========================================================
  static const List<BoxShadow> raised = shadow2;

  /// ==========================================================
  /// SHADOW / OVERLAP
  /// A hero card overlapping a photo header
  /// ==========================================================
  static const List<BoxShadow> overlap = [
    BoxShadow(
      color: Color(0x1F14171C), // 12%
      blurRadius: 32,
      offset: Offset(0, 12),
      spreadRadius: 0,
    ),
  ];

  /// ==========================================================
  /// SHADOW / FLOATING
  /// Floating navigation bar. Same as shadow3.
  /// ==========================================================
  static const List<BoxShadow> floating = shadow3;

  /// ==========================================================
  /// SHADOW / SEGMENT
  /// Selected option of a segmented control
  /// ==========================================================
  static const List<BoxShadow> segment = [
    BoxShadow(
      color: Color(0x1F14171C), // 12%
      blurRadius: 2,
      offset: Offset(0, 1),
      spreadRadius: 0,
    ),
  ];
}
