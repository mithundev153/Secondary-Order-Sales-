import 'package:flutter/services.dart';

class PercentageInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text;

    if (text.isEmpty) {
      return newValue;
    }

    // "." -> "0."
    if (text.startsWith('.')) {
      text = '0$text';
    }

    // Allow only digits with optional decimal
    if (!RegExp(r'^\d*\.?\d*$').hasMatch(text)) {
      return oldValue;
    }

    // If it's just a dot (handled above with 0.), but in case:
    if (text == '.') {
      text = '0.';
    }

    final value = double.tryParse(text);
    if (value == null) {
      return oldValue;
    }

    if (value < 0 || value > 100) {
      return oldValue;
    }

    if (newValue.text.startsWith('.')) {
      return TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: newValue.selection.end + 1),
      );
    }

    return newValue;
  }
}
