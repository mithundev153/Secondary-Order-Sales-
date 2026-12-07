import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_amount_tooltip.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_animated_bar.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_count_up.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_entrance.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_mini_stat.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_motion.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_section_card.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tag.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tint_tile.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tone.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/presentation/smart/texts/headline.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// The verdict beside a [DashboardPaceCard]'s title, e.g. "On pace · 1.02" with a rising arrow.
class DashboardPaceTag {
  final String text;
  final DashboardTone tone;

  /// An SVG asset leading the text.
  final String? icon;

  const DashboardPaceTag({required this.text, required this.tone, this.icon});
}

/// Achievement against target beside a [DashboardPaceCard]'s figure, with a marker for how
/// much of the period has gone.
class DashboardPaceMeter {
  /// 0–100.
  final double achievedPercent;

  /// 0–100; null for a single day, which has no pace until it is over.
  final double? elapsedPercent;

  /// Under the bar, e.g. "42.3% of month gone".
  final String? caption;

  const DashboardPaceMeter({required this.achievedPercent, this.elapsedPercent, this.caption});
}

/// One of a [DashboardPaceCard]'s pace figures: a [label], the amount ("—" when null) and a
/// [caption].
class DashboardPaceStat {
  final String label;
  final double? value;
  final String caption;

  const DashboardPaceStat({required this.label, required this.value, required this.caption});
}

/// Hero card: a figure achieved against the period's target, how far through the period we
/// are, and the pace figures under it (run rate, what's needed a day, projection).
class DashboardPaceCard extends StatelessWidget {
  final String title;
  final DashboardPaceTag? tag;
  final double achieved;

  /// Writes [achieved], the stats' values, and every in-between value as they count up.
  final String Function(double value) format;

  /// Writes a figure in full, for one [format] shortens (৳ 1.88 Cr → ৳ 1,88,45,230). Tapping such
  /// a figure pops it up in full; null leaves the figures untappable.
  final String Function(double value)? fullFormat;

  /// Under the figure, e.g. "of ৳ 62.4 L target".
  final String targetText;

  /// Null when there is no target to measure against.
  final DashboardPaceMeter? meter;
  final List<DashboardPaceStat> stats;

  const DashboardPaceCard({
    super.key,
    required this.title,
    this.tag,
    required this.achieved,
    required this.format,
    this.fullFormat,
    required this.targetText,
    this.meter,
    required this.stats,
  });

  static const double _meterMaxWidth = 150;

  static String _percent1(double value) => '${value.toStringAsFixed(1)}%';

  /// [child], which shows [value], tappable to pop the figure up in full when [format] shortens it.
  Widget _tappable({required double value, required String label, required Widget child}) {
    final full = fullFormat;
    return DashboardAmountTooltip(
      value: value,
      format: full ?? format,
      label: label,
      enabled: full != null && full(value) != format(value),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final verdict = tag;
    final paceMeter = meter;
    const ink = AppColors.brand700;

    return DashboardSectionCard(
      elevated: true,
      spacing: UISpace.space2Half,
      children: [
        Row(
          children: [
            Expanded(
              child: TitleSmall(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            if (verdict != null) ...[
              const SizedBox(width: UISpace.space3),
              DashboardEntrance(
                index: 2,
                child: DashboardTag.tone(
                  text: verdict.text,
                  tone: verdict.tone,
                  icon: verdict.icon,
                  size: DashboardTagSize.large,
                ),
              ),
            ],
          ],
        ),
        DashboardTintTile(
          tone: DashboardTone.brand,
          child: Row(
            children: [
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Overline(l.distHomeAchieved, color: ink),
                    const SizedBox(height: UISpace.space1),
                    _tappable(
                      value: achieved,
                      label: title,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: DashboardCountUp(
                          value: achieved,
                          format: format,
                          builder: (text) => TitleLarge(text, maxLines: 1),
                        ),
                      ),
                    ),
                    const SizedBox(height: UISpace.space1),
                    Caption(targetText, color: ink),
                  ],
                ),
              ),
              if (paceMeter != null) ...[
                const SizedBox(width: UISpace.space3),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: _meterMaxWidth),
                      child: _PaceMeter(meter: paceMeter),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, stat) in stats.indexed) ...[
                if (i > 0) const SizedBox(width: UISpace.space2),
                Expanded(
                  child: DashboardMiniStat(
                    label: stat.label,
                    overlineLabel: true,
                    labelColor: AppColors.fgSoft,
                    caption: stat.caption,
                    value: stat.value == null
                        ? const TitleSmall('—', maxLines: 1)
                        : _tappable(
                            value: stat.value ?? 0,
                            label: stat.label,
                            child: DashboardCountUp(
                              value: stat.value ?? 0,
                              delay: DashboardMotion.staggerFor(i + 1),
                              format: format,
                              builder: (text) => TitleSmall(text, maxLines: 1),
                            ),
                          ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _PaceMeter extends StatelessWidget {
  final DashboardPaceMeter meter;

  const _PaceMeter({required this.meter});

  static const double _barHeight = UISpace.space2;
  static const double _markerWidth = UISpace.space0 + UISpace.hairline;
  static const double _markerHeight = UISpace.space3Half;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    const ink = AppColors.brand700;
    final achieved = meter.achievedPercent;
    final elapsed = meter.elapsedPercent;
    final caption = meter.caption;
    final duration = DashboardMotion.of(context, DashboardMotion.fill);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardCountUp(
          value: achieved,
          format: DashboardPaceCard._percent1,
          builder: (text) => LabelBold(text, color: ink, align: TextAlign.right, maxLines: 1),
        ),
        const SizedBox(height: UISpace.space1Half),
        Semantics(
          label: elapsed == null
              ? l.distHomeAchievedOfTodayLabel(DashboardPaceCard._percent1(achieved))
              : l.distHomeAchievedWithElapsedLabel(
                  DashboardPaceCard._percent1(achieved),
                  DashboardPaceCard._percent1(elapsed),
                ),
          child: ExcludeSemantics(
            child: SizedBox(
              height: _barHeight,
              child: LayoutBuilder(
                builder: (context, constraints) => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    DashboardAnimatedBar(
                      fraction: achieved / 100,
                      color: AppColors.primary,
                      trackColor: AppColors.bgDefault,
                      height: _barHeight,
                      borderRadius: UIRadius.xs,
                      minWidth: _barHeight,
                    ),
                    if (elapsed != null)
                      // The "time gone" marker slides in from the start alongside the fill.
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: (elapsed / 100).clamp(0.0, 1.0)),
                        duration: duration,
                        curve: DashboardMotion.emphasized,
                        builder: (context, t, child) => Positioned(
                          left: constraints.maxWidth * t - _markerWidth / 2,
                          top: (_barHeight - _markerHeight) / 2,
                          child: child ?? const SizedBox.shrink(),
                        ),
                        child: Container(
                          width: _markerWidth,
                          height: _markerHeight,
                          decoration: const BoxDecoration(color: AppColors.fgDefault, borderRadius: UIRadius.xs),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (caption != null) ...[
          const SizedBox(height: UISpace.space1Half),
          Caption(
            caption,
            color: ink,
            align: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}
