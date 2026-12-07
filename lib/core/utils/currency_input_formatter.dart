import 'package:flutter/services.dart';
import 'package:secondary_sales/core/utils/app_number_format.dart';

class CurrencyInputFormatter extends TextInputFormatter {
  static final _formatter = AppNumberFormat.integer;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text;

    if (text.isEmpty) {
      return const TextEditingValue();
    }

    // Count raw cursor position (excluding commas)
    int rawCursor = 0;
    for (int i = 0; i < newValue.selection.end; i++) {
      if (text[i] != ',') rawCursor++;
    }

    // Remove commas
    text = text.replaceAll(',', '');

    // "." -> "0."
    if (text.startsWith('.')) {
      text = '0$text';
      rawCursor++;
    }

    // Allow only digits with optional decimal (2 digits max)
    if (!RegExp(r'^\d*\.?\d{0,2}$').hasMatch(text)) {
      return oldValue;
    }

    final hasDecimal = text.contains('.');
    final parts = text.split('.');

    String integerPart = parts[0];
    String decimalPart = parts.length > 1 ? parts[1] : '';

    // Remove unnecessary leading zeros, but preserve them if the string is all zeros.
    // This prevents the amount from collapsing to a single '0' when deleting the leading non-zero digit.
    if (integerPart.length > 1) {
      if (!RegExp(r'^0+$').hasMatch(integerPart)) {
        integerPart = integerPart.replaceFirst(RegExp(r'^0+'), '');
      }
    }

    // Limit length to prevent overflow in downstream parsing
    if (integerPart.length > 15) {
      return oldValue;
    }

    String formatted = '';
    int count = 0;
    for (int i = integerPart.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        formatted = ',$formatted';
      }
      formatted = integerPart[i] + formatted;
      count++;
    }

    if (hasDecimal) {
      formatted += '.$decimalPart';
    }

    // Calculate new cursor
    int formattedCursor = 0;
    int rawCount = 0;

    while (formattedCursor < formatted.length && rawCount < rawCursor) {
      if (formatted[formattedCursor] != ',') {
        rawCount++;
      }
      formattedCursor++;
    }

    formattedCursor = formattedCursor.clamp(0, formatted.length);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formattedCursor),
    );
  }
}