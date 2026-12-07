import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/button_token.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/danger_button_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/presentation/smart/texts/headline.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// Why a v2 detail page could not load, with a retry button when [onRetry] is given.
class DetailErrorView extends StatelessWidget {
  final String message;

  /// Keys the [message], so tests and robots can read why the page failed.
  final Key? messageKey;
  final VoidCallback? onRetry;

  const DetailErrorView({super.key, required this.message, this.messageKey, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final retry = onRetry;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(UISpace.paddingL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: UISpace.space16,
              height: UISpace.space16,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.danger50),
              child: const Icon(Icons.error_outline, color: AppColors.danger, size: UISpace.iconM),
            ),
            const SizedBox(height: UISpace.space4),
            TitleSmall(l.somethingWentWrong, color: AppColors.fgDefault, align: TextAlign.center),
            const SizedBox(height: UISpace.space1),
            BodySmall(message, key: messageKey, align: TextAlign.center, color: AppColors.fgMuted),
            if (retry != null) ...[
              const SizedBox(height: UISpace.space4),
              DangerButtonWidget(size: ButtonSize.md, text: l.retryButton, onPressed: retry),
            ],
          ],
        ),
      ),
    );
  }
}
