import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/button_token.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/primary_button_widget.dart';
import 'package:secondary_sales/core/presentation/smart/detail/detail_sticky_footer.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/presentation/smart/texts/headline.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// The bar pinned under an order being reviewed: what it comes to beside the button that submits
/// it, with an optional [notice] above them, such as a `DetailFooterNote` of what submitting asks
/// first.
class DetailSubmitFooter extends StatelessWidget {
  final String amountLabel;
  final String amount;
  final String buttonText;

  /// Keys the button, so tests and robots can find it.
  final Key? buttonKey;

  /// Spins the button and stops it taking taps.
  final bool isLoading;

  /// Null disables the button, e.g. while the order is empty.
  final VoidCallback? onSubmit;
  final Widget? notice;

  const DetailSubmitFooter({
    super.key,
    required this.amountLabel,
    required this.amount,
    required this.buttonText,
    this.buttonKey,
    required this.isLoading,
    required this.onSubmit,
    this.notice,
  });

  @override
  Widget build(BuildContext context) {
    final above = notice;

    return DetailStickyFooter(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (above != null) ...[above, const SizedBox(height: UISpace.space2Half)],
          Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Overline(amountLabel, color: AppColors.fgMuted),
                  TitleSmall(amount, color: AppColors.fgDefault, maxLines: 1),
                ],
              ),
              const SizedBox(width: UISpace.space3),
              Expanded(
                child: PrimaryButtonWidget(
                  key: buttonKey,
                  size: ButtonSize.lg,
                  width: double.infinity,
                  text: buttonText,
                  isLoading: isLoading,
                  onPressed: isLoading ? null : onSubmit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
