import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

class ActionResultDialog {
  static Future<void> show({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String message,
    String closeText = 'Close',
    Color accentColor = AppColors.primary,
    bool barrierDismissible = true,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (dialogContext) => _ActionResultDialogContent(
        icon: icon,
        title: title,
        message: message,
        closeText: closeText,
        accentColor: accentColor,
      ),
    );
  }
}

class _ActionResultDialogContent extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String closeText;
  final Color accentColor;

  const _ActionResultDialogContent({
    required this.icon,
    required this.title,
    required this.message,
    required this.closeText,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.bgDefault,
      shape: RoundedRectangleBorder(borderRadius: UIRadius.lg),
      insetPadding: const EdgeInsets.symmetric(horizontal: UISpace.paddingL),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          UISpace.paddingL,
          UISpace.space6,
          UISpace.paddingL,
          UISpace.paddingL,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: UISpace.space16,
              height: UISpace.space16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accentColor.withValues(alpha: 0.12),
              ),
              child: Icon(icon, color: accentColor, size: UISpace.iconL),
            ),
            const SizedBox(height: UISpace.space4),
            Label(title, align: TextAlign.center, color: AppColors.fgDefault),
            const SizedBox(height: UISpace.space2),
            BodySmall(message, align: TextAlign.center, color: AppColors.fgMuted),
            const SizedBox(height: UISpace.space5),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Label(closeText, color: accentColor),
            ),
          ],
        ),
      ),
    );
  }
}
