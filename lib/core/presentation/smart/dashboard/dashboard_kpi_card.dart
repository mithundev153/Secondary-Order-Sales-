import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_amount_tooltip.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_card_title.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_count_up.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_entrance.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_motion.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_section_card.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tint_tile.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tone.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tone_legend.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// One figure of a [DashboardKpiCard], tinted by its topic's [tone].
class DashboardKpi {
  final DashboardTone tone;
  final String label;
  final double value;

  /// Writes [value], and every in-between value as it counts up.
  final String Function(double value) format;

  /// Writes [value] in full, for a figure [format] shortens (৳ 1.88 Cr → ৳ 1,88,45,230). When the
  /// two differ, tapping the value pops it up in full; null leaves the value untappable.
  final String Function(double value)? fullFormat;

  /// Set small after the value, e.g. "%" or " days".
  final String unit;

  /// A line under the value, in the tone's ink, e.g. "of 240 active".
  final String? caption;

  /// The band's dot colour and word, e.g. green "Healthy"; shown when both are given.
  final DashboardTone? bandTone;
  final String? bandLabel;

  /// The change against the comparison period, e.g. "▲ 8.2%".
  final String? delta;
  final Color deltaColor;

  const DashboardKpi({
    required this.tone,
    required this.label,
    required this.value,
    required this.format,
    this.fullFormat,
    this.unit = '',
    this.caption,
    this.bandTone,
    this.bandLabel,
    this.delta,
    this.deltaColor = AppColors.fgSoft,
  });
}

/// Key numbers as tinted tiles, two to a row: a [title] with what the changes are against
/// ([basis]), a legend of the topics' tones ([groups]), then the [tiles] in order.
class DashboardKpiCard extends StatelessWidget {
  final String title;

  /// E.g. "Change vs Sep 1–4"; null when there is no comparison.
  final String? basis;
  final List<(DashboardTone, String)> groups;
  final List<DashboardKpi> tiles;

  const DashboardKpiCard({super.key, required this.title, this.basis, required this.groups, required this.tiles});

  @override
  Widget build(BuildContext context) {
    return DashboardSectionCard(
      spacing: UISpace.space3,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DashboardCardTitle(title, trailing: basis, trailingWraps: true),
            const SizedBox(height: UISpace.space2Half),
            DashboardToneLegend(groups: groups),
          ],
        ),
        Column(
          children: [
            for (var row = 0; row * 2 < tiles.length; row++) ...[
              if (row > 0) const SizedBox(height: UISpace.space2),
              DashboardEntrance(
                index: row,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = row * 2; i < row * 2 + 2; i++) ...[
                        if (i > row * 2) const SizedBox(width: UISpace.space2),
                        Expanded(
                          child: i < tiles.length
                              ? DashboardKpiTile(kpi: tiles[i], delay: DashboardMotion.staggerFor(row))
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// A [DashboardKpi] on its tone's tint: the label, the value counting up after [delay], the
/// caption, and the band and change when it has them.
class DashboardKpiTile extends StatelessWidget {
  final DashboardKpi kpi;
  final Duration delay;

  const DashboardKpiTile({super.key, required this.kpi, this.delay = Duration.zero});

  static const double _dotSize = UISpace.space2;

  @override
  Widget build(BuildContext context) {
    final bandTone = kpi.bandTone;
    final bandLabel = kpi.bandLabel;
    final caption = kpi.caption;
    final delta = kpi.delta;
    final hasBand = bandTone != null && bandLabel != null;
    final full = kpi.fullFormat;
    final textTheme = Theme.of(context).textTheme;
    final semantics = [
      '${kpi.label}: ${kpi.format(kpi.value)}${kpi.unit}',
      ?caption,
      if (hasBand) bandLabel,
      ?delta,
    ].join('. ');

    return Semantics(
      container: true,
      label: semantics,
      child: ExcludeSemantics(
        child: DashboardTintTile(
          tone: kpi.tone,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Overline(kpi.label.toUpperCase(), color: kpi.tone.ink, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: UISpace.space1),
              // A shortened figure taps open in full.
              DashboardAmountTooltip(
                value: kpi.value,
                format: (v) => '${(full ?? kpi.format)(v)}${kpi.unit}',
                label: kpi.label,
                enabled: full != null && full(kpi.value) != kpi.format(kpi.value),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: DashboardCountUp(
                    value: kpi.value,
                    delay: delay,
                    format: kpi.format,
                    builder: (text) => Text.rich(
                      TextSpan(
                        text: text,
                        children: [
                          if (kpi.unit.isNotEmpty)
                            TextSpan(
                              text: kpi.unit,
                              style: textTheme.labelSmall?.copyWith(color: AppColors.fgSoft),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      style: textTheme.headlineSmall?.copyWith(color: AppColors.fgDefault),
                    ),
                  ),
                ),
              ),
              if (caption != null) ...[
                const SizedBox(height: UISpace.space1),
                Caption(caption, color: kpi.tone.ink),
              ],
              if (hasBand || delta != null) ...[
                const SizedBox(height: UISpace.space1),
                Wrap(
                  spacing: UISpace.space2,
                  runSpacing: UISpace.space0,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (bandTone != null && bandLabel != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: _dotSize,
                            height: _dotSize,
                            decoration: BoxDecoration(color: bandTone.strong, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: UISpace.space1),
                          Caption(bandLabel, color: AppColors.fgSoft, maxLines: 1),
                        ],
                      ),
                    if (delta != null) Caption(delta, color: kpi.deltaColor, maxLines: 1),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
