import 'package:flutter/material.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// What a widget that failed to build shows in release builds, in place of the red error screen.
/// It may sit outside the app's localizations, so its one line is plain English.
class AppErrorView extends StatelessWidget {
  const AppErrorView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(
        padding: EdgeInsets.all(UISpace.space4),
        child: DecoratedBox(
          decoration: BoxDecoration(color: AppColors.danger50, borderRadius: UIRadius.lg),
          child: Padding(
            padding: EdgeInsets.all(UISpace.space4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline_rounded, color: AppColors.danger),
                SizedBox(width: UISpace.space2),
                Flexible(
                  child: Text(
                    'Something went wrong here.',
                    style: TextStyle(color: AppColors.danger700, fontSize: 14, decoration: TextDecoration.none),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
