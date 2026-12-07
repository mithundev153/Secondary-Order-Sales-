import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/card/app_card_widget.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A list rendered as one card rather than a card per row.
///
/// Only the outer corners of the group are rounded — rows in between meet
/// square, separated by a hairline `Divider`, which the caller interleaves so
/// it decides where the rules fall.
///
/// The children are clipped to the card radius, so a row's own ink splash or
/// background stays inside the rounded corners.
class GroupedCardWidget extends StatelessWidget {
  final List<Widget> children;

  const GroupedCardWidget({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    return AppCardWidget(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: UIRadius.md,
        child: Column(children: children),
      ),
    );
  }
}
