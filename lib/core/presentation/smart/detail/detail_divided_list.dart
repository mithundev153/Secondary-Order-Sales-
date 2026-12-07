import 'package:flutter/material.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';

/// Rows one under another with a hairline between each pair and [spacing] either side of it, as on
/// a v2 detail card's info and contact lists.
class DetailDividedList extends StatelessWidget {
  final List<Widget> children;

  /// Space above and below each divider.
  final double spacing;

  /// Space above the first row.
  final double leading;

  /// Space below the last row.
  final double trailing;

  const DetailDividedList({
    super.key,
    required this.children,
    required this.spacing,
    this.leading = 0,
    this.trailing = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++)
          Container(
            padding: EdgeInsets.only(
              top: i == 0 ? leading : spacing,
              bottom: i == children.length - 1 ? trailing : spacing,
            ),
            decoration: i == 0
                ? null
                : const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.borderDefault)),
                  ),
            child: children[i],
          ),
      ],
    );
  }
}
