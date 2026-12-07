import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/asset_icons.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/dashboard/presentation/widgets/ui_kit/ui_kit_section.dart';

/// The dashboard building blocks: KPI tiles, rings, bars, pills, tags and tiles.
class UiKitDashboardTab extends StatefulWidget {
  const UiKitDashboardTab({super.key});

  @override
  State<UiKitDashboardTab> createState() => _UiKitDashboardTabState();
}

class _UiKitDashboardTabState extends State<UiKitDashboardTab> {
  int _period = 0;

  static String _taka(double value) => '৳ ${value.toStringAsFixed(0)}';

  @override
  Widget build(BuildContext context) {
    return UiKitList(
      children: [
        const UiKitSection('Header pieces'),
        UiKitDemo(
          'DashboardHeaderGradient + DashboardAvatar + DashboardHeaderIcon',
          child: ClipRRect(
            borderRadius: UIRadius.xl,
            child: SizedBox(
              height: 96,
              child: Stack(
                children: [
                  const Positioned.fill(child: DashboardHeaderGradient()),
                  Padding(
                    padding: const EdgeInsets.all(UISpace.space4),
                    child: Row(
                      children: [
                        const DashboardAvatar(initials: 'MZ'),
                        const SizedBox(width: UISpace.space3),
                        const Expanded(child: LabelBold('Mithun Zonal Manager', color: AppColors.fgInverse)),
                        DashboardHeaderIcon(icon: AssetIcons.bell, semanticLabel: 'Notifications', onTap: () {}),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        UiKitDemo(
          'DashboardSegmentedControl',
          child: DashboardSegmentedControl(
            labels: const ['Today', 'Week', 'Month'],
            selected: _period,
            onSelected: (index) => setState(() => _period = index),
            style: DashboardSegmentedStyle.onSurface,
          ),
        ),
        const UiKitDemo('DashboardOfflineBanner', child: DashboardOfflineBanner(text: "You're offline")),

        const UiKitSection('KPIs'),
        UiKitDemo(
          'DashboardKpiCard',
          child: DashboardKpiCard(
            title: 'Sales',
            basis: 'This month',
            groups: const [(DashboardTone.brand, 'Achieved'), (DashboardTone.warning, 'Target')],
            tiles: const [
              DashboardKpi(tone: DashboardTone.brand, label: 'Achieved', value: 482500, format: _taka),
              DashboardKpi(tone: DashboardTone.warning, label: 'Target', value: 600000, format: _taka),
            ],
          ),
        ),
        UiKitDemo(
          'DashboardMiniStat + DashboardCountUp',
          child: Row(
            children: [
              Expanded(
                child: DashboardMiniStat(
                  label: 'Orders',
                  value: DashboardCountUp(
                    value: 128,
                    format: (v) => v.toStringAsFixed(0),
                    builder: (text) => TitleSmall(text),
                  ),
                  caption: 'today',
                ),
              ),
              const SizedBox(width: UISpace.space3),
              Expanded(
                child: DashboardMiniStat(
                  label: 'Outlets',
                  value: DashboardCountUp(
                    value: 46,
                    format: (v) => v.toStringAsFixed(0),
                    builder: (text) => TitleSmall(text),
                  ),
                  caption: 'visited',
                ),
              ),
            ],
          ),
        ),

        const UiKitSection('Charts'),
        UiKitDemo(
          'DashboardRing',
          child: Align(
            alignment: Alignment.centerLeft,
            child: DashboardRing(
              size: 96,
              strokeWidth: 10,
              trackColor: AppColors.steel100,
              segments: const [
                DashboardRingSegment(fraction: 0.55, color: AppColors.primary),
                DashboardRingSegment(fraction: 0.2, color: AppColors.warning),
              ],
              child: const LabelBold('75%'),
            ),
          ),
        ),
        const UiKitDemo(
          'DashboardSplitBar + DashboardToneLegend',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DashboardSplitBar(
                segments: [
                  DashboardSplitSegment(60, AppColors.primary),
                  DashboardSplitSegment(25, AppColors.warning),
                  DashboardSplitSegment(15, AppColors.danger),
                ],
              ),
              SizedBox(height: UISpace.space3),
              DashboardToneLegend(
                groups: [
                  (DashboardTone.brand, 'Delivered'),
                  (DashboardTone.warning, 'Pending'),
                  (DashboardTone.danger, 'Returned'),
                ],
              ),
            ],
          ),
        ),
        const UiKitDemo(
          'DashboardAnimatedBar',
          child: DashboardAnimatedBar(fraction: 0.7, color: AppColors.success, trackColor: AppColors.steel100, height: 10),
        ),

        const UiKitSection('Pills, tags & tiles'),
        const UiKitDemo(
          'DashboardPill',
          child: Wrap(
            spacing: UISpace.space2,
            runSpacing: UISpace.space2,
            children: [
              DashboardPill(text: 'On track', tone: DashboardTone.success),
              DashboardPill(text: 'Behind', tone: DashboardTone.danger),
              DashboardPill(text: 'Info', tone: DashboardTone.info),
            ],
          ),
        ),
        UiKitDemo(
          'DashboardTag.tone',
          child: Wrap(
            spacing: UISpace.space2,
            children: [
              DashboardTag.tone(text: 'New', tone: DashboardTone.brand),
              DashboardTag.tone(text: 'Returns', tone: DashboardTone.returns, size: DashboardTagSize.small),
            ],
          ),
        ),
        const UiKitDemo(
          'DashboardTintTile',
          child: DashboardTintTile(tone: DashboardTone.teal, child: LabelBold('A tinted tile for a highlight')),
        ),
        const UiKitDemo(
          'DashboardSectionCard + DashboardCardTitle',
          child: DashboardSectionCard(
            title: 'Top outlets',
            trailingText: 'This week',
            children: [
              BodySmall('Rahim Store — ৳ 12,500'),
              BodySmall('Karim Traders — ৳ 9,800'),
            ],
          ),
        ),
        UiKitDemo(
          'DashboardInlineError',
          child: DashboardInlineError(title: "Couldn't load", message: 'Check your internet and try again.', onRetry: () {}),
        ),
        const UiKitDemo('DashboardDivider', child: DashboardDivider()),
      ],
    );
  }
}
