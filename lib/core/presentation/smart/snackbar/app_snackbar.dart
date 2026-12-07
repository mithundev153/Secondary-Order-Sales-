import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

enum AppSnackBarType { success, warning, info }

class AppSnackBar {
  AppSnackBar._();

  static void show({
    required BuildContext context,
    required String message,
    AppSnackBarType type = AppSnackBarType.info,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    Color backgroundColor;
    IconData? icon;

    switch (type) {
      case AppSnackBarType.success:
        backgroundColor = AppColors.success;
        icon = Icons.check_circle_outline;
        break;
      case AppSnackBarType.warning:
        backgroundColor = AppColors.warning;
        icon = Icons.warning_amber_rounded;
        break;
      case AppSnackBarType.info:
        backgroundColor = AppColors.primary;
        icon = Icons.info_outline;
        break;
    }

    final snackBar = SnackBar(
      backgroundColor: backgroundColor,
      behavior: SnackBarBehavior.floating,
      duration: duration,
      action: actionLabel != null && onAction != null
          ? SnackBarAction(label: actionLabel, textColor: AppColors.fgInverse, onPressed: onAction)
          : null,
      shape: const RoundedRectangleBorder(
        borderRadius: UIRadius.md,
      ),
      content: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.white, size: UISpace.iconS),
            const SizedBox(width: UISpace.space3),
          ],
          Expanded(
            child: BodySmall(
              message,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }

  static void showSuccess({
    required BuildContext context,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    show(
      context: context,
      message: message,
      type: AppSnackBarType.success,
      duration: duration,
    );
  }

  static void showWarning({
    required BuildContext context,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    show(
      context: context,
      message: message,
      type: AppSnackBarType.warning,
      duration: duration,
    );
  }

  static void showInfo({
    required BuildContext context,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    show(
      context: context,
      message: message,
      type: AppSnackBarType.info,
      duration: duration,
    );
  }
}
