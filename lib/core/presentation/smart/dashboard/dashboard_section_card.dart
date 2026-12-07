import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_card_title.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/theme/app_shadows.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/core/presentation/smart/smart_depth.dart';

/// White rounded section used by every card on the v2 dashboards. The [elevated] variant (the
/// hero card that overlaps the header) swaps the border for a shadow.
class DashboardSectionCard extends StatelessWidget {
  final String? title;
  final String? trailingText;
  final List<Widget> children;
  final double spacing;
  final bool elevated;

  /// Lets a long [trailingText] wrap, right-aligned, beside a short title, instead of the title
  /// giving way to it.
  final bool trailingWraps;

  final EdgeInsetsGeometry padding;

  const DashboardSectionCard({
    super.key,
    this.title,
    this.trailingText,
    required this.children,
    this.spacing = UISpace.space4,
    this.elevated = false,
    this.trailingWraps = false,
    this.padding = const EdgeInsets.all(UISpace.paddingM),
  });

  @override
  Widget build(BuildContext context) {
    final heading = title;
    final items = <Widget>[
      if (heading != null) DashboardCardTitle(heading, trailing: trailingText, trailingWraps: trailingWraps),
      ...children,
    ];

    return Smart3DBox(
      radius: UIRadius.xxl,
      depth: elevated ? SmartDepth.high : SmartDepth.mid,
      sheen: false,
      child: Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: AppColors.bgDefault,
          borderRadius: UIRadius.xxl,
          border: elevated ? null : Border.all(color: AppColors.borderDefault),
          boxShadow: elevated ? AppShadows.raised : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) SizedBox(height: spacing),
              items[i],
            ],
          ],
        ),
      ),
    );
  }
}
