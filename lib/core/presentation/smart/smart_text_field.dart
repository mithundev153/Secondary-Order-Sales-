import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:secondary_sales/core/presentation/smart/smart_depth.dart';
import 'package:secondary_sales/core/presentation/smart/smart_tone.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A text field that does the usual chores itself:
///
/// - a label above the box, with a red `*` when [isRequired];
/// - a brand border and a soft glow while focused;
/// - a password eye when [obscureText], a clear (×) button otherwise while there is text;
/// - the error under the box with an icon, and a little shake when it appears;
/// - works inside a [Form]: [validator] runs on `validate()` like a `TextFormField`.
///
/// ```dart
/// SmartTextField(
///   controller: _email,
///   label: 'Email',
///   prefixIcon: Icons.mail_outline_rounded,
///   keyboardType: TextInputType.emailAddress,
///   validator: (v) => (v ?? '').isEmpty ? 'Enter your email' : null,
/// )
/// ```
class SmartTextField extends StatefulWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hint;

  /// A line under the box while there is no error.
  final String? helper;
  final IconData? prefixIcon;
  final String? prefixText;

  /// Shown after the built-in eye / clear button.
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final String? Function(String? value)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool obscureText;
  final bool isRequired;
  final bool enabled;
  final bool readOnly;

  /// Show the clear (×) button while focused and not empty. Ignored for password fields.
  final bool clearable;
  final int maxLines;
  final int? maxLength;

  const SmartTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.helper,
    this.prefixIcon,
    this.prefixText,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.autofillHints,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.obscureText = false,
    this.isRequired = false,
    this.enabled = true,
    this.readOnly = false,
    this.clearable = true,
    this.maxLines = 1,
    this.maxLength,
  });

  @override
  State<SmartTextField> createState() => _SmartTextFieldState();
}

class _SmartTextFieldState extends State<SmartTextField> with SingleTickerProviderStateMixin {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  late final AnimationController _shake = AnimationController(vsync: this, duration: SmartMotion.slow);

  bool _obscured = true;
  String? _shownError;

  TextEditingController get _controller => widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_rebuild);
    _controller.addListener(_rebuild);
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _focus.removeListener(_rebuild);
    _controller.removeListener(_rebuild);
    _ownController?.dispose();
    _ownFocus?.dispose();
    _shake.dispose();
    super.dispose();
  }

  /// Shakes once when an error newly appears.
  void _noticeError(String? error) {
    if (error != null && error != _shownError) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        HapticFeedback.mediumImpact();
        _shake.forward(from: 0);
      });
    }
    _shownError = error;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return FormField<String>(
      initialValue: _controller.text,
      validator: widget.validator == null ? null : (_) => widget.validator!(_controller.text),
      enabled: widget.enabled,
      builder: (field) {
        final error = field.errorText;
        _noticeError(error);

        final focused = _focus.hasFocus;
        final hasText = _controller.text.isNotEmpty;
        final borderColor = error != null
            ? AppColors.danger
            : focused
            ? AppColors.primary
            : AppColors.borderDefault;
        final glow = error != null ? AppColors.danger : AppColors.primary;
        final iconColor = error != null
            ? AppColors.danger
            : focused
            ? AppColors.primary
            : AppColors.fgMuted;

        final box = AnimatedContainer(
          duration: SmartMotion.normal,
          curve: SmartMotion.curve,
          constraints: BoxConstraints(minHeight: widget.maxLines > 1 ? 96 : 52),
          // 3D: at rest the field is pressed into the page (darker at the top); focused, it rises
          // to a white surface with a coloured ring and a shadow.
          decoration: BoxDecoration(
            gradient: focused ? null : Smart3D.inset(widget.enabled ? AppColors.steel50 : AppColors.bgMuted),
            color: focused ? AppColors.bgDefault : null,
            borderRadius: UIRadius.lg,
            border: Border.all(color: borderColor, width: focused || error != null ? 1.6 : 1),
            boxShadow: [
              if (focused || error != null) BoxShadow(color: glow.withValues(alpha: 0.12), spreadRadius: 4),
              if (focused) ...Smart3D.shadow(SmartDepth.low, tint: glow),
            ],
          ),
          child: Row(
            crossAxisAlignment: widget.maxLines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              if (widget.prefixIcon != null)
                Padding(
                  padding: EdgeInsets.only(left: UISpace.space3, top: widget.maxLines > 1 ? UISpace.space3 : 0),
                  child: Icon(widget.prefixIcon, size: 20, color: iconColor),
                ),
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  enabled: widget.enabled,
                  readOnly: widget.readOnly,
                  onTap: widget.onTap,
                  obscureText: widget.obscureText && _obscured,
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  inputFormatters: widget.inputFormatters,
                  autofillHints: widget.autofillHints,
                  maxLines: widget.obscureText ? 1 : widget.maxLines,
                  maxLength: widget.maxLength,
                  style: text.bodyLarge?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w500),
                  cursorColor: AppColors.primary,
                  onChanged: (value) {
                    field.didChange(value);
                    widget.onChanged?.call(value);
                  },
                  onSubmitted: widget.onSubmitted,
                  decoration: InputDecoration(
                    isDense: true,
                    filled: false,
                    counterText: '',
                    hintText: widget.hint,
                    hintStyle: text.bodyLarge?.copyWith(color: AppColors.fgFaint),
                    prefixText: widget.prefixText,
                    prefixStyle: text.bodyLarge?.copyWith(color: AppColors.fgMuted),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: UISpace.space3,
                      vertical: UISpace.space3Half,
                    ),
                  ),
                ),
              ),
              if (widget.obscureText)
                _FieldIcon(
                  icon: _obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: iconColor,
                  onTap: () => setState(() => _obscured = !_obscured),
                )
              else if (widget.clearable && focused && hasText && widget.enabled && !widget.readOnly)
                _FieldIcon(
                  icon: Icons.cancel_rounded,
                  color: AppColors.fgFaint,
                  onTap: () {
                    _controller.clear();
                    field.didChange('');
                    widget.onChanged?.call('');
                  },
                ),
              if (widget.suffix != null)
                Padding(padding: const EdgeInsets.only(right: UISpace.space3), child: widget.suffix),
            ],
          ),
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.label != null) ...[
              Text.rich(
                TextSpan(
                  text: widget.label,
                  children: [
                    if (widget.isRequired)
                      const TextSpan(
                        text: ' *',
                        style: TextStyle(color: AppColors.danger),
                      ),
                  ],
                ),
                style: text.labelLarge?.copyWith(
                  color: focused ? AppColors.primary : AppColors.fgDefault,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: UISpace.space2),
            ],
            AnimatedBuilder(
              animation: _shake,
              builder: (context, child) => Transform.translate(
                offset: Offset(math.sin(_shake.value * math.pi * 4) * 6 * (1 - _shake.value), 0),
                child: child,
              ),
              child: box,
            ),
            AnimatedSize(
              duration: SmartMotion.normal,
              curve: SmartMotion.curve,
              alignment: Alignment.topLeft,
              child: error != null
                  ? Padding(
                      padding: const EdgeInsets.only(top: UISpace.space1Half),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.error_outline_rounded, size: 16, color: AppColors.danger),
                          const SizedBox(width: UISpace.space1),
                          Expanded(
                            child: Text(error, style: text.labelMedium?.copyWith(color: AppColors.danger)),
                          ),
                        ],
                      ),
                    )
                  : widget.helper != null
                  ? Padding(
                      padding: const EdgeInsets.only(top: UISpace.space1Half),
                      child: Text(widget.helper!, style: text.labelMedium?.copyWith(color: AppColors.fgMuted)),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        );
      },
    );
  }
}

class _FieldIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _FieldIcon({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, size: 20, color: color),
      visualDensity: VisualDensity.compact,
    );
  }
}
