import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/primary_button_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

class ConfirmActionDialog {
  static Future<bool?> show({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String message,
    required String confirmText,
    String discardText = 'Discard',
    Color accentColor = AppColors.warning,
    Color confirmColor = AppColors.danger,
    bool barrierDismissible = true,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (dialogContext) => _ConfirmActionDialogContent(
        icon: icon,
        title: title,
        message: message,
        confirmText: confirmText,
        discardText: discardText,
        accentColor: accentColor,
        confirmColor: confirmColor,
      ),
    );
  }
}

class _ConfirmActionDialogContent extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String confirmText;
  final String discardText;
  final Color accentColor;
  final Color confirmColor;

  const _ConfirmActionDialogContent({
    required this.icon,
    required this.title,
    required this.message,
    required this.confirmText,
    required this.discardText,
    required this.accentColor,
    required this.confirmColor,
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
            PrimaryButtonWidget(
              width: double.infinity,
              text: confirmText,
              backgroundColor: confirmColor,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: UISpace.space2),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Label(discardText, color: AppColors.fgDefault),
            ),
          ],
        ),
      ),
    );
  }
}
