import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/button_token.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/ghost_button_widget.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/primary_button_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/presentation/smart/texts/headline.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

class ExitConfirmationDialog {
  ExitConfirmationDialog._();

  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: UISpace.paddingL),
          shape: RoundedRectangleBorder(borderRadius: UIRadius.xl),
          child: Padding(
            padding: const EdgeInsets.all(UISpace.paddingL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: UISpace.space20,
                  height: UISpace.space20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.08),
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: AppColors.primary,
                    size: UISpace.iconL,
                  ),
                ),
                const SizedBox(height: UISpace.space4),
                HeadlineSmall(AppLocalizations.of(dialogContext)!.exitAppTitle, align: TextAlign.center),
                const SizedBox(height: UISpace.space2),
                BodySmall(
                  AppLocalizations.of(dialogContext)!.exitAppDescription,
                  align: TextAlign.center,
                  color: AppColors.fgMuted,
                ),
                const SizedBox(height: UISpace.space6),
                Row(
                  children: [
                    Expanded(
                      child: GhostButtonWidget(
                        text: AppLocalizations.of(dialogContext)!.cancel,
                        size: ButtonSize.lg,
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                      ),
                    ),
                    const SizedBox(width: UISpace.space3),
                    Expanded(
                      child: PrimaryButtonWidget(
                        text: AppLocalizations.of(dialogContext)!.exitButton,
                        size: ButtonSize.lg,
                        backgroundColor: AppColors.danger,
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
