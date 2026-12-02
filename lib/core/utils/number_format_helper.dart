class NumberFormatHelper {
  NumberFormatHelper._();

  static String format(String raw) {
    final trimmed = raw.trim();

    final pureNumeric = double.tryParse(trimmed);
    if (pureNumeric != null) {
      return abbreviate(pureNumeric);
    }

    final match = RegExp(r'([-\d.]+)').firstMatch(trimmed);
    if (match != null) {
      final numPart = double.tryParse(match.group(1) ?? '');
      if (numPart != null) {
        final prefix = trimmed.substring(0, match.start);
        final suffix = trimmed.substring(match.end);
        return '$prefix${abbreviate(numPart)}$suffix';
      }
    }

    return trimmed;
  }

  static String abbreviate(double value) {
    final absVal = value.abs();
    final sign = value < 0 ? '-' : '';

    if (absVal >= 1000000000) {
      return '$sign${(absVal / 1000000000).toStringAsFixed(_decimalsFor(absVal / 1000000000))}B';
    }
    if (absVal >= 1000000) {
      return '$sign${(absVal / 1000000).toStringAsFixed(_decimalsFor(absVal / 1000000))}M';
    }
    if (absVal >= 1000) {
      return '$sign${(absVal / 1000).toStringAsFixed(_decimalsFor(absVal / 1000))}K';
    }
    if (absVal == absVal.roundToDouble()) {
      return '$sign${absVal.toStringAsFixed(0)}';
    }
    return '$sign${absVal.toStringAsFixed(2)}';
  }

  static int _decimalsFor(double scaled) => scaled == scaled.roundToDouble() ? 0 : 1;
}
