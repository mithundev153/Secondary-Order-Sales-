import 'package:gbserp/l10n/app_localizations.dart';

/// What a new password must be: at least 8 characters, with a letter and a number. The forgot- and
/// change-password forms check the same rules (the server checks them again).
abstract final class PasswordRules {
  static const int minLength = 8;

  /// Null when [value] is a good new password, else why not.
  static String? check(AppLocalizations l, String? value) {
    final text = value ?? '';
    if (text.isEmpty) return l.passwordNewRequired;
    if (text.length < minLength || !RegExp('[A-Za-z]').hasMatch(text) || !RegExp('[0-9]').hasMatch(text)) {
      return l.passwordRules(minLength);
    }
    return null;
  }

  /// Null when [confirm] matches [password].
  static String? confirm(AppLocalizations l, String? confirm, String password) =>
      (confirm ?? '') == password ? null : l.passwordMismatch;
}
