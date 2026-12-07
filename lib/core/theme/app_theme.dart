import 'package:flutter/material.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

class AppTheme {
  AppTheme._();

  /// English text is Plus Jakarta Sans; Bangla is Noto Sans Bengali, which every style also falls
  /// back to, so a Bangla name inside English text still renders in the right font.
  static const String _latinFontFamily = 'PlusJakartaSans';
  static const String _banglaFontFamily = 'NotoSansBengali';

  static double _getHeight({
    required String fontFamily,
    required double interHeight,
    required double banglaHeight,
  }) {
    return fontFamily == _banglaFontFamily ? banglaHeight : interHeight;
  }

  /// A design system type style. Size, line height and letter spacing are in px, as the design system
  /// gives them. Hind Siliguri takes the bn-* scale: a step larger, with taller leading so matras and
  /// conjuncts don't clip, and no letter spacing. Hind Siliguri stops at 700, so a style heavier than
  /// that gives [banglaFontWeight] too.
  static TextStyle _designSystemStyle({
    required String fontFamily,
    required double fontSize,
    required double lineHeight,
    required double banglaFontSize,
    required double banglaLineHeight,
    required FontWeight fontWeight,
    FontWeight? banglaFontWeight,
    double letterSpacing = 0,
    Color color = AppColors.fgDefault,
    List<FontFeature>? fontFeatures,
  }) {
    final isBangla = fontFamily == _banglaFontFamily;
    final size = isBangla ? banglaFontSize : fontSize;

    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: isBangla ? (banglaFontWeight ?? fontWeight) : fontWeight,
      height: (isBangla ? banglaLineHeight : lineHeight) / size,
      letterSpacing: isBangla ? 0 : letterSpacing,
      fontFeatures: fontFeatures,
      color: color,
    );
  }

  static ThemeData getTheme(String fontFamily) {
    /// ======================================================
    /// DESIGN SYSTEM · title-sm
    /// Card titles, list-row titles, app bar titles.
    /// Inter · 17/24 · 600
    /// Hind Siliguri · 17 · 600 · LH 1.5 (the design system has no bn-title-sm)
    /// ======================================================
    final titleSmall = _designSystemStyle(
      fontFamily: fontFamily,
      fontSize: 17,
      lineHeight: 24,
      banglaFontSize: 17,
      banglaLineHeight: 17 * 1.5,
      fontWeight: FontWeight.w600,
    );

    final textTheme = TextTheme(
      /// ====================================================
      /// DESIGN SYSTEM · display
      /// Big KPI figures on dashboards.
      /// Inter · 32/40 · 800 · -0.02em · tabular figures
      /// Hind Siliguri · 32 · 700 · LH 1.4 · tabular figures (the design system has no bn-display;
      /// 700 is the heaviest Hind Siliguri weight)
      /// ====================================================
      displayLarge: _designSystemStyle(
        fontFamily: fontFamily,
        fontSize: 32,
        lineHeight: 40,
        banglaFontSize: 32,
        banglaLineHeight: 32 * 1.4,
        fontWeight: FontWeight.w800,
        banglaFontWeight: FontWeight.w700,
        letterSpacing: -0.64,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),

      /// ====================================================
      /// DESIGN SYSTEM · title-lg
      /// Screen titles in large app bars; figures in a ring.
      /// Inter · 24/32 · 800 · -0.01em
      /// Hind Siliguri (bn-title-lg) · 24/36 · 700
      /// ====================================================
      displayMedium: _designSystemStyle(
        fontFamily: fontFamily,
        fontSize: 24,
        lineHeight: 32,
        banglaFontSize: 24,
        banglaLineHeight: 36,
        fontWeight: FontWeight.w800,
        banglaFontWeight: FontWeight.w700,
        letterSpacing: -0.24,
      ),

      /// ====================================================
      /// DESIGN SYSTEM · title-sm
      /// ====================================================
      displaySmall: titleSmall,

      /// ====================================================
      /// H2
      /// Inter · 30px · 700 · LH 1.15
      /// Hind Siliguri · 30px · 700 · LH 1.3
      /// ====================================================
      headlineLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 30,
        fontWeight: FontWeight.w700,
        height: _getHeight(
          fontFamily: fontFamily,
          interHeight: 1.15,
          banglaHeight: 1.3,
        ),
        color: AppColors.fgDefault,
      ),

      /// ====================================================
      /// H3
      /// Inter · 24px · 600 · LH 1.3
      /// Hind Siliguri · 24px · 600 · LH 1.4
      /// ====================================================
      headlineMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: _getHeight(
          fontFamily: fontFamily,
          interHeight: 1.3,
          banglaHeight: 1.4,
        ),
        color: AppColors.fgDefault,
      ),

      /// ====================================================
      /// DESIGN SYSTEM · title
      /// Sheet and dialog titles, section heads.
      /// Inter · 20/28 · 700 · -0.01em
      /// Hind Siliguri (bn-title) · 20/30 · 600
      /// ====================================================
      headlineSmall: _designSystemStyle(
        fontFamily: fontFamily,
        fontSize: 20,
        lineHeight: 28,
        banglaFontSize: 20,
        banglaLineHeight: 30,
        fontWeight: FontWeight.w700,
        banglaFontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),

      /// ====================================================
      /// DESIGN SYSTEM · title-sm
      /// The AppBar's default title style.
      /// ====================================================
      titleLarge: titleSmall,

      /// ====================================================
      /// TITLE MD
      /// ====================================================
      titleMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: _getHeight(
          fontFamily: fontFamily,
          interHeight: 1.3,
          banglaHeight: 1.4,
        ),
        color: AppColors.fgDefault,
      ),

      /// ====================================================
      /// DESIGN SYSTEM · body-lg
      /// Long-form text, empty-state body.
      /// Inter · 16/24 · 400
      /// Hind Siliguri (bn-body-lg) · 16/26 · 400
      /// ====================================================
      bodyLarge: _designSystemStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        lineHeight: 24,
        banglaFontSize: 16,
        banglaLineHeight: 26,
        fontWeight: FontWeight.w400,
      ),

      /// ====================================================
      /// DESIGN SYSTEM · body
      /// Default text in rows, cards and forms.
      /// Inter · 14/20 · 400
      /// Hind Siliguri (bn-body) · 15/24 · 400
      /// ====================================================
      bodyMedium: _designSystemStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        lineHeight: 20,
        banglaFontSize: 15,
        banglaLineHeight: 24,
        fontWeight: FontWeight.w400,
      ),

      /// ====================================================
      /// DESIGN SYSTEM · label / body-strong
      /// Buttons, tabs, input labels; amounts inside body text.
      /// Inter · 14/20 · 0.005em
      /// Hind Siliguri (bn-label) · 15/22
      /// The weight stays 500 for the older Label; LabelBold sets the
      /// design system's 600.
      /// ====================================================
      labelLarge: _designSystemStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        lineHeight: 20,
        banglaFontSize: 15,
        banglaLineHeight: 22,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.07,
      ),

      /// ====================================================
      /// EYEBROW
      /// Inter · 12px · 600 · LH 1.3
      /// Hind Siliguri · 12px · 600 · LH 1.5
      /// ====================================================
      labelMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: _getHeight(
          fontFamily: fontFamily,
          interHeight: 1.3,
          banglaHeight: 1.5,
        ),
        color: AppColors.fgSoft,
      ),

      /// ====================================================
      /// DESIGN SYSTEM · caption
      /// Metadata, helper text, chip text.
      /// Inter · 12/16 · 600
      /// Hind Siliguri (bn-caption) · 13/20 · 500
      /// ====================================================
      labelSmall: _designSystemStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        lineHeight: 16,
        banglaFontSize: 13,
        banglaLineHeight: 20,
        fontWeight: FontWeight.w600,
        banglaFontWeight: FontWeight.w500,
        color: AppColors.fgSoft,
      ),
    );

    return ThemeData(
      // useMaterial3: true,

      /// Inter for Latin, Hind Siliguri for Bangla, on the text styles the theme doesn't set too.
      fontFamily: fontFamily,

      /// ======================================================
      /// COLOR SCHEME
      /// ======================================================
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.fgInverse,

        secondary: AppColors.secondary,
        onSecondary: AppColors.fgInverse,

        error: AppColors.danger,
        onError: AppColors.fgInverse,

        surface: AppColors.bgDefault,
        onSurface: AppColors.fgDefault,

        outline: AppColors.controlBorder,
        outlineVariant: AppColors.borderDefault,
        scrim: AppColors.scrim,
      ),

      /// ======================================================
      /// SCAFFOLD
      /// ======================================================
      scaffoldBackgroundColor: AppColors.bg,

      /// ======================================================
      /// APP BAR
      /// ======================================================
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: false,
        backgroundColor: AppColors.bgDefault,
        foregroundColor: AppColors.fgDefault,
        surfaceTintColor: Colors.transparent,
      ),

      /// ======================================================
      /// CARD
      /// ======================================================
      cardTheme: CardThemeData(
        color: AppColors.bgDefault,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: UIRadius.lg,
          side: const BorderSide(
            color: AppColors.borderDefault,
          ),
        ),
      ),

      /// ======================================================
      /// DIALOG
      /// ======================================================
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.bgDefault,
        surfaceTintColor: Colors.transparent,
        barrierColor: AppColors.scrim,
        shape: RoundedRectangleBorder(
          borderRadius: UIRadius.lg,
        ),
      ),

      /// ======================================================
      /// BOTTOM SHEET
      /// ======================================================
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.bgDefault,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: AppColors.scrim,
        shape: RoundedRectangleBorder(
          borderRadius: UIRadius.sheetTop,
        ),
      ),

      /// ======================================================
      /// DIVIDER
      /// ======================================================
      dividerTheme: const DividerThemeData(
        color: AppColors.borderDefault,
        thickness: 1,
      ),

      /// ======================================================
      /// INPUT DECORATION
      /// Base Style Only
      /// ======================================================
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.bgMuted;
          }

          return AppColors.bgDefault;
        }),

        /// 12 + a 24px body-lg line + 12 is the 48px control height.
        contentPadding: const EdgeInsets.symmetric(
          horizontal: UISpace.space3,
          vertical: UISpace.space3,
        ),

        hintStyle: const TextStyle(
          color: AppColors.fgMuted,
        ),

        labelStyle: const TextStyle(
          color: AppColors.fgSoft,
        ),

        helperStyle: const TextStyle(
          color: AppColors.fgMuted,
        ),

        border: OutlineInputBorder(
          borderRadius: UIRadius.md,
          borderSide: const BorderSide(
            color: AppColors.borderDefault,
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: UIRadius.md,
          borderSide: const BorderSide(
            color: AppColors.borderDefault,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: UIRadius.md,
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 1.5,
          ),
        ),

        disabledBorder: OutlineInputBorder(
          borderRadius: UIRadius.md,
          borderSide: BorderSide.none,
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: UIRadius.md,
          borderSide: const BorderSide(
            color: AppColors.danger,
          ),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: UIRadius.md,
          borderSide: const BorderSide(
            color: AppColors.danger,
            width: 1.5,
          ),
        ),
      ),

      /// ======================================================
      /// TEXT THEME
      /// ======================================================
      textTheme: textTheme.apply(fontFamilyFallback: const [_banglaFontFamily]),

      /// ======================================================
      /// ICON THEME
      /// ======================================================
      iconTheme: const IconThemeData(
        color: AppColors.fgDefault,
      ),

      /// ======================================================
      /// SNACKBAR
      /// ======================================================
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.bgInverse,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.fgInverse,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: UIRadius.md,
        ),
      ),

      /// ======================================================
      /// CHECKBOX
      /// The outline shows while unchecked; checked fills primary.
      /// ======================================================
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: UIRadius.checkbox,
        ),
        side: const BorderSide(
          color: AppColors.controlBorder,
          width: 2,
        ),
      ),

      /// ======================================================
      /// RADIO
      /// ======================================================
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.fgFaint;
          }

          if (states.contains(WidgetState.selected)) {
            return AppColors.primary;
          }

          return AppColors.controlBorder;
        }),
      ),

      /// ======================================================
      /// SWITCH
      /// ======================================================
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(AppColors.bgDefault),

        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.bgMuted;
          }

          if (states.contains(WidgetState.selected)) {
            return AppColors.primary;
          }

          return AppColors.controlBorder;
        }),

        trackOutlineColor: const WidgetStatePropertyAll(AppColors.transparent),
      ),

      /// ======================================================
      /// SPLASH
      /// ======================================================
      splashColor: AppColors.brand100.withValues(alpha: 0.3),
      highlightColor: Colors.transparent,
    );
  }

  static ThemeData get lightTheme => getTheme(_latinFontFamily);

  /// For the app in Bangla: the bn-* type scale in Noto Sans Bengali.
  static ThemeData get banglaTheme => getTheme(_banglaFontFamily);
}
