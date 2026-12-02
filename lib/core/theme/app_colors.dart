import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  /// ==========================================================
  /// BRAND BLUE (Primary Brand)
  /// ==========================================================

  static const Color brand50 = Color(0xFFE6F0FF);
  static const Color brand100 = Color(0xFFB3D4FF);
  static const Color brand200 = Color(0xFF80B8FF);
  static const Color brand300 = Color(0xFF4D9CFF);
  static const Color brand400 = Color(0xFF267AE6);
  static const Color brand500 = Color(0xFF0057B8); // primary
  static const Color brand600 = Color(0xFF004A9C);
  static const Color brand700 = Color(0xFF003D80);
  static const Color brand800 = Color(0xFF003064);
  static const Color brand900 = Color(0xFF002348);

  /// Main Brand Colors
  static const Color primary = brand500;
  static const Color secondary = Color(0xFF4A82D2);

  /// Tonal button fill, selected rows, the active nav pill; and the text and icons that sit on it.
  static const Color primarySoft = brand50;
  static const Color onPrimarySoft = brand700;

  /// Brand moments only: the pulse mark on splash and a reached target. Same as [secondary].
  static const Color accent = secondary;

  /// ==========================================================
  /// STEEL (Neutral Ramp)
  /// ==========================================================

  static const Color steel50 = Color(0xFFF6F7F8); // bg
  static const Color steel100 = Color(0xFFE9EBEE); // bgMuted / borderDefault
  static const Color steel200 = Color(0xFFD2D6DC); // borderStrong
  static const Color steel300 = Color(0xFFB1B8C1); // fgFaint
  static const Color steel400 = Color(0xFF8B95A3);
  static const Color steel500 = Color(0xFF6B7585); // fgMuted
  static const Color steel600 = Color(0xFF4F5866);
  static const Color steel700 = Color(0xFF3A414C); // fgSoft
  static const Color steel800 = Color(0xFF262B34);
  static const Color steel900 = Color(0xFF14171C); // fgDefault

  /// ==========================================================
  /// SEMANTIC COLORS
  /// ==========================================================

  static const Color success = Color(0xFF2D9A4D);
  static const Color warning = Color(0xFFF56700);
  static const Color danger = Color(0xFFD83A3A);
  static const Color info = Color(0xFF1F5FBF); // borderFocus

  /// Soft tints for status fills, and the darker inks that sit on them.
  static const Color success50 = Color(0xFFE8F5EC);
  static const Color success700 = Color(0xFF1E6B35); // text on success50
  static const Color warning50 = Color(0xFFFFF1E5);
  static const Color warning100 = Color(0xFFFFE0C2); // outline on a warning-tinted surface
  static const Color warning700 = Color(0xFF9A4200); // text on warning50
  static const Color danger50 = Color(0xFFFCECEC);
  static const Color danger700 = Color(0xFFA42828); // text on danger50
  static const Color info50 = Color(0xFFE8F0FB);
  static const Color info700 = Color(0xFF174A96); // text on info50

  /// ==========================================================
  /// PEACOCK ACCENTS
  /// ==========================================================

  static const Color indigo = Color(0xFF4318FF);
  static const Color orange = Color(0xFFF56700);
  static const Color teal = Color(0xFF1EA7A4);
  static const Color green = Color(0xFF2D9A4D);
  static const Color darkBlueGray = Color(0xFF3A414C);
  static const Color magenta = magenta500;

  /// ==========================================================
  /// TEAL (Accent Ramp)
  /// ==========================================================

  static const Color teal50 = Color(0xFFE4F6F6); // soft tint / tile fill
  static const Color teal700 = Color(0xFF12706E); // text on teal50

  /// ==========================================================
  /// MAGENTA (Accent Ramp)
  /// ==========================================================

  static const Color magenta50 = Color(0xFFFBEAF3); // soft tint / tile fill
  static const Color magenta500 = Color(0xFFB0307A); // accent
  static const Color magenta700 = Color(0xFF8F2463); // text on magenta50

  /// ==========================================================
  /// AMBER (Accent Ramp)
  /// ==========================================================

  static const Color amber50 = Color(0xFFFFF4D1); // soft tint, e.g. batch chips
  static const Color amber600 = Color(0xFFC77700); // variance stock marks; graphic use, not text
  static const Color amber700 = Color(0xFF6E5000); // text on amber50

  /// ==========================================================
  /// VIOLET (Accent Ramp)
  /// ==========================================================

  static const Color violet700 = Color(0xFF6B4FBB); // class C outlet chip, with fgInverse text

  /// ==========================================================
  /// ROLES
  /// ==========================================================
  ///
  /// Who someone is, never how a control behaves: the avatar ring, the role chip and the stripe under
  /// the status bar. A role chip sets the role colour as text on its soft ground.

  static const Color roleSo = brand500; // Sales Officer
  static const Color roleSoSoft = brand50;
  static const Color roleDist = Color(0xFFB34C00); // Distributor: a darker orange, so chip text reads
  static const Color roleDistSoft = warning50;
  static const Color roleMgr = indigo; // Manager
  static const Color roleMgrSoft = Color(0xFFEEEAFF);

  /// ==========================================================
  /// SEMANTIC DESIGN TOKENS
  /// ==========================================================
  ///
  /// Based on:
  /// Surface / Foreground / Border system
  /// from your design image.

  /// ==========================================================
  /// SURFACE
  /// ==========================================================

  /// App page background
  static const Color bg = steel50;

  /// Cards / sheets / containers
  static const Color bgDefault = Color(0xFFFFFFFF);

  /// Subtle backgrounds
  static const Color bgMuted = steel100;

  /// Dark surfaces
  static const Color bgInverse = Color(0xFF0A3C87);
  static const Color slateGray = Color(0xFF6B7585);

  /// Behind dialogs and bottom sheets (steel900 at 50%)
  static const Color scrim = Color(0x8014171C);

  /// ==========================================================
  /// FOREGROUND (TEXT)
  /// ==========================================================

  /// Primary text
  static const Color fgDefault = steel900;

  /// Secondary text
  static const Color fgSoft = steel700;

  /// Tertiary text
  static const Color fgMuted = steel500;

  /// Disabled text
  static const Color fgFaint = steel300;

  /// Text on dark surfaces
  static const Color fgInverse = Color(0xFFFFFFFF);

  /// ==========================================================
  /// BORDER
  /// ==========================================================

  /// Default borders
  static const Color borderDefault = steel100;

  /// Strong/emphasized borders
  static const Color borderStrong = steel200;

  /// Checkbox, radio, switch-track and outline-button outlines. 3:1 on white, where borderStrong is
  /// too light for a control.
  static const Color controlBorder = steel400;

  /// Focus ring / active border
  static const Color borderFocus = info;

  static const Color transparent = Colors.transparent;

  /// ==========================================================
  /// Others
  /// ==========================================================

  static const Color disabledPrimary = Color(0xFF8FAFDF);
  static const Color buttonHover = Color(0xFF0C4BA8);
  static const Color gradientStart = Color(0xFFD32F2F);
  static const Color gradientEnd = Color(0xFF4A148C);
  static const Color tradeOfferBg = Color(0xFFFEF3E5);
  static const Color tradeOfferFg = warning700; // text on tradeOfferBg

  static const Color amberBg = Color(0xFFF5B301);
  static const Color amberBg1 = Color(0xFFE8A33D);
  static const Color goodsReturn = Color(0xFFF3701D);
}
