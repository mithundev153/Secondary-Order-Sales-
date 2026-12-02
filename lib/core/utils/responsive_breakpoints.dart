class ResponsiveBreakpoints {
  ResponsiveBreakpoints._();

  static bool isSmallPhone(double width) => width < 360;

  static bool isTablet(double width) => width >= 600;
  static const double maxContentWidth = 640;
}
