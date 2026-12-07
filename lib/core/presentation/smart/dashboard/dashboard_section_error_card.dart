import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/button_token.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/soft_button_widget.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_motion.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_section_card.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tag.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tone.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/presentation/smart/texts/headline.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// Stands in for a dashboard card whose section failed to load: the card's own [title], so it is
/// clear which part of the page is missing, why it is missing, and a button that loads just that
/// section again. Shaped like a [DashboardSectionCard], so the page keeps its rhythm and the real
/// card can cross-fade in over it once the retry comes back.
///
/// While [retrying] the button spins and can't be pressed again; the message stays put, so nothing
/// jumps before the result is in.
class DashboardSectionErrorCard extends StatelessWidget {
  /// The title of the card this one stands in for, e.g. "Stock health".
  final String title;

  /// Why it failed, as the API or the network put it.
  final String message;
  final VoidCallback onRetry;
  final bool retrying;

  /// The device is offline: says so rather than blaming the section.
  final bool offline;

  /// For the hero slot that overlaps the header: a shadow rather than a border.
  final bool elevated;

  const DashboardSectionErrorCard({
    super.key,
    required this.title,
    required this.message,
    required this.onRetry,
    this.retrying = false,
    this.offline = false,
    this.elevated = false,
  });

  /// The icon badge's diameter.
  static const double _badge = UISpace.space10;

  /// The decorative ring behind the badge.
  static const double _halo = UISpace.space12 + UISpace.space1;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final tone = offline ? DashboardTone.warning : DashboardTone.danger;
    final reason = message.trim().isEmpty ? l.somethingWentWrong : message.trim();

    return DashboardSectionCard(
      elevated: elevated,
      spacing: UISpace.space3,
      children: [
        Row(
          children: [
            Expanded(
              child: TitleSmall(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(width: UISpace.space2),
            DashboardTag.tone(
              text: offline ? l.offline : l.dashboardSectionNotLoaded,
              tone: tone,
              size: DashboardTagSize.small,
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(UISpace.space4, UISpace.space5, UISpace.space4, UISpace.space4),
          decoration: BoxDecoration(
            color: AppColors.bg,
            borderRadius: UIRadius.lg,
            border: Border.all(color: AppColors.borderDefault),
          ),
          child: Column(
            children: [
              _Badge(tone: tone, offline: offline, retrying: retrying, size: _badge, halo: _halo),
              const SizedBox(height: UISpace.space3),
              LabelBold(
                offline ? l.dashboardSectionOfflineTitle : l.dashboardSectionErrorTitle,
                align: TextAlign.center,
                maxLines: 2,
              ),
              const SizedBox(height: UISpace.space1),
              Semantics(
                liveRegion: true,
                child: BodySmall(
                  reason,
                  color: AppColors.fgMuted,
                  align: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: UISpace.space4),
              SoftButtonWidget(
                text: l.dashboardSectionTryAgain,
                size: ButtonSize.md,
                width: double.infinity,
                isLoading: retrying,
                prefixIcon: const Icon(Icons.refresh_rounded),
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The icon in its tinted circle, inside a fainter halo; while a retry is on its way the icon
/// gives way to a small spinner in the same tone.
class _Badge extends StatelessWidget {
  final DashboardTone tone;
  final bool offline;
  final bool retrying;
  final double size;
  final double halo;

  const _Badge({
    required this.tone,
    required this.offline,
    required this.retrying,
    required this.size,
    required this.halo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: halo,
      height: halo,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: tone.orb),
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: tone.soft),
        child: AnimatedSwitcher(
          duration: DashboardMotion.of(context, DashboardMotion.quick),
          child: retrying
              ? SizedBox.square(
                  key: const ValueKey(true),
                  dimension: UISpace.iconMd,
                  child: CircularProgressIndicator(strokeWidth: 2, color: tone.ink),
                )
              : Icon(
                  offline ? Icons.cloud_off_rounded : Icons.sync_problem_rounded,
                  key: const ValueKey(false),
                  size: UISpace.iconLg,
                  color: tone.ink,
                ),
        ),
      ),
    );
  }
}
