class FormValidators {
  static String? Function(String?) requiredTextValidator(String message) {
    return (value) {
      if (value == null || value.trim().isEmpty) {
        return message;
      }
      return null;
    };
  }

  static String? Function(T?) requiredDropdownValidator<T>(String message) {
    return (value) {
      if (value == null) {
        return message;
      }
      return null;
    };
  }

  /// A Bangladeshi mobile number: 11 digits starting 013–019. Spaces, dashes and a leading
  /// +88 / 88 are ignored. Empty gets [requiredMessage]; anything else that is not such a
  /// number gets [formatMessage].
  static String? Function(String?) bdMobileNumberValidator(String requiredMessage, String formatMessage) {
    return (value) {
      final raw = value?.trim() ?? '';
      if (raw.isEmpty) {
        return requiredMessage;
      }
      if (normalizeBdMobile(raw) == null) {
        return formatMessage;
      }
      return null;
    };
  }

  /// [raw] as an 11-digit number (01XXXXXXXXX), or null when it is not a Bangladeshi mobile
  /// number. Use it to send the same form the validator accepted.
  static String? normalizeBdMobile(String raw) {
    var digits = raw.replaceAll(RegExp(r'[\s\-()]'), '');
    if (digits.startsWith('+')) digits = digits.substring(1);
    if (digits.startsWith('88') && digits.length == 13) digits = digits.substring(2);
    return RegExp(r'^01[3-9]\d{8}$').hasMatch(digits) ? digits : null;
  }
}
