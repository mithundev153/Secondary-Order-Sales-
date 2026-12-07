import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:secondary_sales/core/presentation/smart/text_fields/otp_sms_retriever.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:pinput/pinput.dart';

/// The app's OTP entry field — one look and one behaviour for every screen that
/// asks for a code.
///
/// [length] is free: 4, 5 and 6 digit codes all live here. The boxes are sized
/// from the width the field is handed rather than from a fixed number, so a
/// longer code narrows its boxes instead of overflowing, and no caller has to do
/// that arithmetic itself.
///
/// Leave [controller] null for the common case of reading the code through
/// [onChanged] / [onCompleted]. Pass one when the screen needs to drive the
/// field — clearing it after a rejected code, for instance.
///
/// ```dart
/// OtpInputFieldWidget(
///   length: 6,
///   enableSmsAutofill: true,
///   onChanged: (code) => setState(() => _code = code),
/// )
/// ```
class OtpInputFieldWidget extends StatefulWidget {
  const OtpInputFieldWidget({
    super.key,
    required this.length,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.onSmsCodeReceived,
    this.enabled = true,
    this.autofocus = false,
    this.hasError = false,
    this.errorText,
    this.enableSmsAutofill = false,
    this.senderPhoneNumber,
  }) : assert(length > 0, 'An OTP field needs at least one digit');

  /// How many digits the code has.
  final int length;

  /// Owned by the caller when supplied — create and dispose it there. Left null,
  /// the field manages its own.
  final TextEditingController? controller;

  /// Owned by the caller when supplied. Left null, the field manages its own.
  final FocusNode? focusNode;

  /// Fires on every keystroke with the code entered so far.
  final ValueChanged<String>? onChanged;

  /// Fires once the last digit lands.
  final ValueChanged<String>? onCompleted;

  /// Fires when a code arrives over SMS, before the field fills itself with it.
  /// Only reached while [enableSmsAutofill] is on.
  final ValueChanged<String>? onSmsCodeReceived;

  /// Whether the field accepts input.
  final bool enabled;

  /// Whether the field takes focus and raises the keyboard on first build.
  final bool autofocus;

  /// Paints the boxes in the error style. Stays visible while the field is
  /// focused, so a rejected code still reads as rejected as the user retypes.
  final bool hasError;

  /// Message rendered under the boxes while [hasError] is set. Localize it at
  /// the call site. Screens that render their own error block leave it null.
  final String? errorText;

  /// Listens for the code over SMS on Android, filling the field once the user
  /// accepts the consent prompt. See [OtpSmsRetriever] for what other platforms do.
  final bool enableSmsAutofill;

  /// Narrows [enableSmsAutofill] to messages from this sender.
  final String? senderPhoneNumber;

  @override
  State<OtpInputFieldWidget> createState() => _OtpInputFieldWidgetState();
}

class _OtpInputFieldWidgetState extends State<OtpInputFieldWidget> {
  /// Gap between two boxes.
  static const double _gap = UISpace.space2;

  /// The band a box is sized within: never wider, so a 4 digit code does not
  /// sprawl, and never narrower, so a 6 digit code stays tappable on a small phone.
  static const double _maxBoxWidth = UISpace.space12;
  static const double _minBoxWidth = UISpace.space8;

  /// Height is fixed, so codes of different lengths still line up screen to screen.
  static const double _boxHeight = UISpace.space12;

  static const double _borderWidth = 1.0;
  static const double _focusedBorderWidth = 2.0;

  static const double _cursorRadius = UISpace.space3;

  /// An OTP is digits only — anything else the keyboard offers is dropped.
  static final List<TextInputFormatter> _digitsOnly = [FilteringTextInputFormatter.digitsOnly];

  OtpSmsRetriever? _smsRetriever;

  @override
  void initState() {
    super.initState();

    /// Pinput reads the retriever once, on its own initState, so this is built
    /// here rather than in build().
    if (widget.enableSmsAutofill) {
      _smsRetriever = OtpSmsRetriever(
        codeLength: widget.length,
        senderPhoneNumber: widget.senderPhoneNumber,
        onCodeReceived: (code) {
          if (mounted) widget.onSmsCodeReceived?.call(code);
        },
      );
    }
  }

  /// Divides the width on offer between the boxes and their gaps, then keeps the
  /// result inside the size band above.
  double _resolveBoxWidth(double maxWidth) {
    if (!maxWidth.isFinite) return _maxBoxWidth;

    final widthForBoxes = maxWidth - _gap * (widget.length - 1);

    return (widthForBoxes / widget.length).clamp(_minBoxWidth, _maxBoxWidth).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        /// =====================================================
        /// PIN THEMES — one base, varied per state
        /// =====================================================
        final defaultPinTheme = PinTheme(
          width: _resolveBoxWidth(constraints.maxWidth),
          height: _boxHeight,
          textStyle: theme.textTheme.headlineSmall?.copyWith(color: AppColors.fgDefault),
          decoration: BoxDecoration(
            color: AppColors.bgDefault,
            borderRadius: UIRadius.lg,
            border: Border.all(color: AppColors.borderStrong, width: _borderWidth),
          ),
        );

        final focusedPinTheme = defaultPinTheme.copyBorderWith(
          border: Border.all(color: AppColors.borderFocus, width: _focusedBorderWidth),
        );

        final submittedPinTheme = defaultPinTheme.copyBorderWith(
          border: Border.all(color: AppColors.borderFocus, width: _borderWidth),
        );

        final followingPinTheme = defaultPinTheme.copyBorderWith(
          border: Border.all(color: AppColors.borderDefault, width: _borderWidth),
        );

        final disabledPinTheme = defaultPinTheme
            .copyWith(
              textStyle: theme.textTheme.headlineSmall?.copyWith(color: AppColors.fgMuted),
            )
            .copyDecorationWith(
              color: AppColors.bgMuted,
              border: Border.all(color: AppColors.borderDefault, width: _borderWidth),
            );

        final errorPinTheme = defaultPinTheme.copyBorderWith(
          border: Border.all(color: AppColors.danger, width: _borderWidth),
        );

        /// =====================================================
        /// FIELD
        /// =====================================================
        return Pinput(
          length: widget.length,
          controller: widget.controller,
          focusNode: widget.focusNode,
          smsRetriever: _smsRetriever,

          enabled: widget.enabled,
          autofocus: widget.autofocus,

          onChanged: widget.onChanged,
          onCompleted: widget.onCompleted,

          defaultPinTheme: defaultPinTheme,
          focusedPinTheme: focusedPinTheme,
          submittedPinTheme: submittedPinTheme,
          followingPinTheme: followingPinTheme,
          disabledPinTheme: disabledPinTheme,
          errorPinTheme: errorPinTheme,

          forceErrorState: widget.hasError,
          // showErrorWhenFocused is missing in newer pinput versions.
          errorText: widget.errorText,
          errorTextStyle: theme.textTheme.bodySmall?.copyWith(color: AppColors.danger),

          separatorBuilder: (_) => const SizedBox(width: _gap),
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,

          keyboardType: TextInputType.number,
          inputFormatters: _digitsOnly,

          pinAnimationType: PinAnimationType.fade,
          hapticFeedbackType: HapticFeedbackType.lightImpact,

          cursor: Container(
            width: _cursorRadius,
            height: _cursorRadius,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}
