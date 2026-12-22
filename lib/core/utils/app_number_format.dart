import 'package:intl/intl.dart';

class AppNumberFormat {
  AppNumberFormat._();

  /// Used for general amounts with 2 decimal places e.g., #,##,###.00
  static NumberFormat get currency => NumberFormat('#,##0.00');

  /// Used for formatting integers (e.g. while typing amounts) e.g., #,##0
  static NumberFormat get integer => NumberFormat('#,##0');

  ///support double values in formatQuantity utility
  static String formatQuantity(double qty) {
    return qty == qty.roundToDouble() ? integer.format(qty) : NumberFormat('#,##0.00').format(qty);
  }

  /// An amount in thousands with at most one decimal, for compact chart labels: 38450 → "38.5".
  static String formatThousands(double amount) {
    return NumberFormat('#,##0.#').format(amount / 1000);
  }

  /// A whole-number percent: 45.6 → "46%". A value above 0 but below 0.5 reads "<1%" rather than
  /// rounding down to a misleading "0%".
  ///
  /// When [value] is mid-animation (a count-up), pass the final figure as [settled] so the label
  /// decides on that, and a count-up towards 45% never flashes "<1%" on its way past zero.
  static String formatPercent(double value, {double? settled}) {
    final reference = settled ?? value;
    if (reference > 0 && reference < 0.5) return '<1%';
    return '${value.round()}%';
  }

  /// Parses a formatted amount string back to double
  static double parseAmount(String text) {
    return double.tryParse(
          text.replaceAll(',', ''),
        ) ??
        0.0;
  }
}
