import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_motion.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/theme/app_shadows.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// Where a [DashboardSegmentedControl] sits, which sets its track and ink.
enum DashboardSegmentedStyle {
  /// On the header gradient: the period tabs. Sized by its parent.
  onBrand,

  /// On a white card's grey track, e.g. a card's figure switch or dimension tabs.
  onSurface;

  double? get _height => this == onSurface ? UISpace.controlSm + UISpace.space1 * 2 : null;

  Color get _track => this == onBrand ? AppColors.brand900.withValues(alpha: 0.28) : AppColors.bg;

  BorderRadius get _trackRadius => this == onBrand ? UIRadius.lgPlus : UIRadius.md;

  BorderRadius get _pillRadius => this == onBrand ? UIRadius.mdPlus : UIRadius.sm;

  List<BoxShadow>? get _pillShadow => this == onBrand ? null : AppShadows.segment;

  Color get _unselected => this == onBrand ? AppColors.fgInverse : AppColors.fgSoft;

  double get _labelPadding => this == onBrand ? UISpace.space1 : UISpace.space0;
}

/// Equal-width options with one white pill that slides to the selected option.
class DashboardSegmentedControl extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;
  final DashboardSegmentedStyle style;

  /// Draws every label at one size — the size the longest one fits at — instead of shrinking each
  /// label on its own, so a short label is not left larger than its long neighbours.
  final bool equalLabelSize;

  const DashboardSegmentedControl({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
    this.style = DashboardSegmentedStyle.onSurface,
    this.equalLabelSize = false,
  });

  static const double _gap = UISpace.space1;

  /// With [equalLabelSize], the label sits over the other labels drawn invisibly, so every segment
  /// is as wide as the longest label and each [FittedBox] shrinks by the same amount.
  Widget _sized(int index, Widget label) {
    if (!equalLabelSize) return label;
    return Stack(
      alignment: Alignment.center,
      children: [
        for (var j = 0; j < labels.length; j++)
          if (j != index)
            ExcludeSemantics(
              child: Opacity(opacity: 0, child: LabelBold(labels[j], maxLines: 1)),
            ),
        label,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final slide = DashboardMotion.of(context, DashboardMotion.slide);
    final fade = DashboardMotion.of(context, DashboardMotion.quick);

    return Container(
      height: style._height,
      padding: const EdgeInsets.all(UISpace.space1),
      decoration: BoxDecoration(color: style._track, borderRadius: style._trackRadius),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final count = labels.length;
          final itemWidth = count == 0 ? 0.0 : (constraints.maxWidth - _gap * (count - 1)) / count;

          return Stack(
            children: [
              if (count > 0)
                AnimatedPositioned(
                  duration: slide,
                  curve: DashboardMotion.emphasized,
                  left: selected.clamp(0, count - 1) * (itemWidth + _gap),
                  top: 0,
                  bottom: 0,
                  width: itemWidth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.bgDefault,
                      borderRadius: style._pillRadius,
                      boxShadow: style._pillShadow,
                    ),
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < count; i++) ...[
                    if (i > 0) const SizedBox(width: _gap),
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: i == selected,
                        inMutuallyExclusiveGroup: true,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onSelected(i),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: style._labelPadding),
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: _sized(
                                  i,
                                  TweenAnimationBuilder<Color?>(
                                    tween: ColorTween(end: i == selected ? AppColors.primary : style._unselected),
                                    duration: fade,
                                    builder: (context, color, _) => LabelBold(labels[i], color: color, maxLines: 1),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
