import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_amount_tooltip.dart';

/// Makes a figure written short — "৳ 1.02 Cr", "− ৳ 2.21 L" — tappable, popping the amount tooltip
/// with [amount] in full, counting up.
///
/// Does nothing when there is no [amount] or [fullFormat], or when [shown] already holds the full
/// figure (an amount under a lakh), so a caller can pass them for every figure without checking.
class DetailAmountTap extends StatelessWidget {
  final double? amount;
  final String Function(double amount)? fullFormat;

  /// The text the [child] shows, to tell whether it is the figure in full already.
  final String shown;

  /// A line over the full figure in the bubble, e.g. "Net payable".
  final String? label;
  final Widget child;

  const DetailAmountTap({
    super.key,
    required this.amount,
    required this.fullFormat,
    required this.shown,
    this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final value = amount;
    final full = fullFormat;
    if (value == null || full == null || shown.contains(full(value))) return child;

    return DashboardAmountTooltip(value: value, format: full, label: label, child: child);
  }
}
