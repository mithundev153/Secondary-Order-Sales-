import 'package:flutter/material.dart';
import 'package:secondary_sales/core/constants/app_test_keys.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/button_token.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/primary_button_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/presentation/smart/texts/headline.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

class AppErrorDialog {
  AppErrorDialog._();

  /// Does nothing for a page that is no longer in the navigator. When a session ends, sign-in
  /// replaces every page, and the requests they had out fail moments later; without this, their
  /// errors would open dialogs over sign-in.
  static Future<void> show({
    required BuildContext context,
    required String? message,
    String? title,
  }) async {
    /// The route's own [Route.isActive], read live: [ModalRoute.isActiveOf] answers as of the
    /// page's last build, which is before sign-in removed it.
    if (!context.mounted || ModalRoute.of(context)?.isActive == false) return;

    return showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          key: AppTestKeys.errorDialog, //Test Key Added (integration test)
          insetPadding: const EdgeInsets.symmetric(horizontal: UISpace.paddingL),
          shape: RoundedRectangleBorder(
            borderRadius: UIRadius.xl,
          ),
          child: Padding(
            padding: const EdgeInsets.all(UISpace.paddingL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// =====================================================
                /// ICON
                /// =====================================================
                Container(
                  height: UISpace.space20,
                  width: UISpace.space20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.warning.withValues(alpha: 0.1),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.warning,
                    size: UISpace.iconL,
                  ),
                ),

                const SizedBox(height: UISpace.space4),

                /// =====================================================
                /// TITLE
                /// =====================================================
                HeadlineSmall(title ?? AppLocalizations.of(context)!.somethingWentWrong),

                const SizedBox(height: UISpace.space2),

                /// =====================================================
                /// MESSAGE
                /// =====================================================
                BodySmall(
                  message,
                  align: TextAlign.center,
                ),

                const SizedBox(height: UISpace.space6),

                /// =====================================================
                /// BUTTON
                /// =====================================================
                PrimaryButtonWidget(
                  key: AppTestKeys.errorDialogDismissButton,
                  //Test Key Added(integration test)
                  width: double.infinity,
                  size: ButtonSize.lg,
                  text: AppLocalizations.of(context)!.discard,
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
