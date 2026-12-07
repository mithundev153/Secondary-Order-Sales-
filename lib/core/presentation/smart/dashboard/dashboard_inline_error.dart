import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/button_token.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/soft_button_widget.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tone.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// A part of a dashboard card that failed while the rest of the card came in, e.g. the running
/// offers under the trade-offer figures: what is missing, why, and a button to load it again. The
/// compact sibling of the DashboardSectionErrorCard, which stands in for a whole card.
class DashboardInlineError extends StatelessWidget {
  /// What is missing, e.g. "Couldn't load the running offers".
  final String title;

  /// Why, as the API or the network put it.
  final String message;
  final VoidCallback onRetry;
  final bool retrying;

  /// [AppColors.bg] inside a card; [AppColors.bgDefault] when it sits on the page itself, for a
  /// part of the top of the page that has no card of its own.
  final Color background;

  const DashboardInlineError({
    super.key,
    required this.title,
    required this.message,
    required this.onRetry,
    this.retrying = false,
    this.background = AppColors.bg,
  });

  static const double _badge = UISpace.controlSm;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    const tone = DashboardTone.danger;
    final reason = message.trim().isEmpty ? l.somethingWentWrong : message.trim();

    return Container(
      padding: const EdgeInsets.all(UISpace.space3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: UIRadius.md,
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        children: [
          Container(
            width: _badge,
            height: _badge,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: tone.soft),
            child: Icon(Icons.sync_problem_rounded, size: UISpace.iconMd, color: tone.ink),
          ),
          const SizedBox(width: UISpace.space3),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LabelBold(title, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: UISpace.space0),
                  Caption(reason, color: AppColors.fgMuted, maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ),
          const SizedBox(width: UISpace.space2),
          SoftButtonWidget(
            text: l.dashboardSectionTryAgain,
            size: ButtonSize.sm,
            isLoading: retrying,
            prefixIcon: const Icon(Icons.refresh_rounded),
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
