import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tone.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/utils/app_number_format.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// How much of each unit an order holds — "24 Pcs", "6 Box" — as tinted chips over its items, each
/// unit in its own tone in order of first appearance.
class DetailUnitChips extends StatelessWidget {
  final List<String> labels;

  const DetailUnitChips({super.key, required this.labels});

  /// Totals [quantities] — each a quantity and its unit — by unit, in order of first appearance,
  /// leaving out any without a unit.
  factory DetailUnitChips.totals(Iterable<(double, String)> quantities, {Key? key}) {
    final totals = <String, double>{};
    for (final (quantity, unit) in quantities) {
      final name = unit.trim();
      if (name.isEmpty) continue;
      totals[name] = (totals[name] ?? 0) + quantity;
    }
    return DetailUnitChips(
      key: key,
      labels: [
        for (final MapEntry(key: unit, value: total) in totals.entries)
          '${AppNumberFormat.formatQuantity(total)} $unit',
      ],
    );
  }

  static const List<DashboardTone> _tones = [
    DashboardTone.brand,
    DashboardTone.teal,
    DashboardTone.magenta,
    DashboardTone.warning,
    DashboardTone.success,
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: UISpace.space1Half,
      runSpacing: UISpace.space1Half,
      children: [
        for (var i = 0; i < labels.length; i++) _UnitChip(text: labels[i], tone: _tones[i % _tones.length]),
      ],
    );
  }
}

class _UnitChip extends StatelessWidget {
  final String text;
  final DashboardTone tone;

  const _UnitChip({required this.text, required this.tone});

  static const double _height = UISpace.space6 + UISpace.space1;
  static const double _swatch = UISpace.space2;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _height,
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space2Half),
      decoration: BoxDecoration(color: tone.soft, borderRadius: UIRadius.pill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: _swatch,
            height: _swatch,
            decoration: BoxDecoration(color: tone.strong, borderRadius: UIRadius.xsPlus),
          ),
          const SizedBox(width: UISpace.space1Half),
          CaptionBold(text, color: tone.ink, maxLines: 1),
        ],
      ),
    );
  }
}
