import 'package:flutter/foundation.dart';
import 'package:pinput/pinput.dart';
import 'package:smart_auth/smart_auth.dart';

/// Bridges the Android SMS User Consent API to Pinput's [SmsRetriever] contract
/// so an OTP field can fill itself from the incoming message.
///
/// Only Android is served here — smart_auth ships no other platform. iOS gets
/// autofill from the keyboard instead, through the `AutofillHints.oneTimeCode`
/// that Pinput sets by default, so [getSmsCode] simply resolves to `null`
/// everywhere except Android and the field stays manual.
class OtpSmsRetriever implements SmsRetriever {
  OtpSmsRetriever({
    required this.codeLength,
    this.senderPhoneNumber,
    this.onCodeReceived,
  }) : assert(codeLength > 0, 'An OTP code needs at least one digit');

  /// Number of digits the code is expected to have. A run of exactly this many
  /// digits is what gets pulled out of the message body.
  final int codeLength;

  /// Restricts the consent prompt to messages from this sender when supplied.
  final String? senderPhoneNumber;

  /// Fires with the code parsed out of the SMS, just before Pinput fills the
  /// field with it. Use it to react to an autofill specifically — a field's
  /// `onChanged` and `onCompleted` cannot tell a typed code from an autofilled one.
  final ValueChanged<String>? onCodeReceived;

  bool _disposed = false;

  /// The consent listener is re-armed after every message so a resent code is
  /// still picked up, and after the API's own five minute timeout expires.
  ///
  /// Pinput consults this after each [getSmsCode], and re-arming is what would
  /// spin were the retriever dead or the platform unable to listen at all —
  /// hence the same guard on both.
  @override
  bool get listenForMultipleSms => _canListen;

  bool get _canListen => !_disposed && !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<String?> getSmsCode() async {
    if (!_canListen) return null;

    final result = await SmartAuth.instance.getSmsWithUserConsentApi(
      senderPhoneNumber: senderPhoneNumber,
    );

    /// The screen may have gone while the consent prompt was up.
    if (_disposed || !result.hasData) return null;

    final code = _extractCode(result.requireData.sms);
    if (code == null) return null;

    onCodeReceived?.call(code);

    return code;
  }

  @override
  Future<void> dispose() {
    _disposed = true;

    return SmartAuth.instance.removeUserConsentApiListener();
  }

  /// Pulls a run of exactly [codeLength] digits out of [sms], ignoring runs that
  /// are part of a longer number such as the sender's phone number.
  String? _extractCode(String sms) {
    final matcher = RegExp('(?:^|\\D)(\\d{$codeLength})(?!\\d)', multiLine: true);

    return matcher.firstMatch(sms)?.group(1);
  }
}
