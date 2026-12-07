import 'package:flutter/material.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

enum ButtonSize {
  xs,
  sm,
  md,
  lg,
  xl,
}

enum AppIconButtonVariant {
  primary,
  secondary,
  ghost,
}

enum AppIconButtonShape {
  square,
  circle,
}

extension ButtonSizeExtension on ButtonSize {
  /// ========================================================
  /// HEIGHT
  /// ========================================================
  double get height {
    switch (this) {
      case ButtonSize.xs:
        return 28;

      case ButtonSize.sm:
        return 32;

      case ButtonSize.md:
        return 40;

      case ButtonSize.lg:
        return 44;

      case ButtonSize.xl:
        return 52;
    }
  }

  /// ========================================================
  /// MIN WIDTH
  /// ========================================================
  double get minWidth {
    switch (this) {
      case ButtonSize.xs:
        return 60;

      case ButtonSize.sm:
        return 72;

      case ButtonSize.md:
        return 88;

      case ButtonSize.lg:
        return 96;

      case ButtonSize.xl:
        return 120;
    }
  }

  /// ========================================================
  /// HORIZONTAL PADDING
  /// ========================================================
  double get horizontalPadding {
    switch (this) {
      case ButtonSize.xs:
        return UISpace.space2;

      case ButtonSize.sm:
        return UISpace.space3;

      case ButtonSize.md:
        return UISpace.space4;

      case ButtonSize.lg:
        return UISpace.space5;

      case ButtonSize.xl:
        return UISpace.space6;
    }
  }

  /// ========================================================
  /// FONT SIZE
  /// ========================================================
  double get fontSize {
    switch (this) {
      case ButtonSize.xs:
        return 12;

      case ButtonSize.sm:
        return 13;

      case ButtonSize.md:
        return 15;

      case ButtonSize.lg:
        return 16;

      case ButtonSize.xl:
        return 18;
    }
  }

  /// ========================================================
  /// ICON SIZE
  /// ========================================================
  double get iconSize {
    switch (this) {
      case ButtonSize.xs:
        return 12;

      case ButtonSize.sm:
        return 14;

      case ButtonSize.md:
        return 16;

      case ButtonSize.lg:
        return 18;

      case ButtonSize.xl:
        return 20;
    }
  }

  /// ========================================================
  /// LOADER SIZE
  /// ========================================================
  double get loaderSize {
    switch (this) {
      case ButtonSize.xs:
        return 12;

      case ButtonSize.sm:
        return 14;

      case ButtonSize.md:
        return 16;

      case ButtonSize.lg:
        return 18;

      case ButtonSize.xl:
        return 20;
    }
  }

  /// ========================================================
  /// ICON GAP
  /// ========================================================
  double get iconGap => UISpace.space2;

  /// ========================================================
  /// TEXT STYLE
  /// ========================================================
  TextStyle textStyle(String fontFamily) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      height: 1.2,
    );
  }
}
