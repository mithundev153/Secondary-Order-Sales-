import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tone.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// What a card's tile colours mean: each tone's swatch beside its group name, e.g. "VALUE ·
/// REACH · DEPTH". Decorative — each tile says what it is — so screen readers skip it.
class DashboardToneLegend extends StatelessWidget {
  final List<(DashboardTone, String)> groups;

  const DashboardToneLegend({super.key, required this.groups});

  static const double _swatchSize = UISpace.space2;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Wrap(
        spacing: UISpace.space4,
        runSpacing: UISpace.space1,
        children: [
          for (final (tone, label) in groups)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: _swatchSize,
                  height: _swatchSize,
                  decoration: BoxDecoration(color: tone.strong, borderRadius: UIRadius.xsPlus),
                ),
                const SizedBox(width: UISpace.space1 + UISpace.hairline),
                // A name wider than the card is cut short rather than overflowing it.
                Flexible(
                  child: Overline(label, color: tone.ink, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
