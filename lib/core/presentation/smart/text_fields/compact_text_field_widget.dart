import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

class CompactTextFieldWidget extends StatefulWidget {
  const CompactTextFieldWidget({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.optionalText,
    this.prefixText,
    this.prefixIcon,
    this.keyboardType,
    this.inputFormatters,
    this.initialValue,
    this.textInputAction,
    this.onChanged,
    this.onFieldSubmitted,
    this.validator,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.maxLength,
    this.onTap,
    this.isRequired = false,
    this.contentPadding,
    this.suffixIcon,
    this.suffixIconConstraints,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;

  final String? labelText;
  final String? hintText;
  final String? optionalText;
  final String? prefixText;

  final IconData? prefixIcon;

  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? initialValue;
  final TextInputAction? textInputAction;

  final ValueChanged<String>? onChanged;

  /// Fires when the keyboard action key is pressed — the search key on a
  /// search field, for example.
  final ValueChanged<String>? onFieldSubmitted;
  final String? Function(String?)? validator;

  final bool obscureText;
  final bool enabled;
  final bool readOnly;

  final int maxLines;
  final int? maxLength;

  final VoidCallback? onTap;

  final bool isRequired;
  final EdgeInsetsGeometry? contentPadding;
  final Widget? suffixIcon;

  /// Size limits for [suffixIcon]. Null keeps Material's 48×48 minimum, which
  /// makes the field taller than one without a suffix.
  final BoxConstraints? suffixIconConstraints;

  @override
  State<CompactTextFieldWidget> createState() => _CompactTextFieldWidgetState();
}

class _CompactTextFieldWidgetState extends State<CompactTextFieldWidget> {
  late bool _isObscured;

  @override
  void initState() {
    super.initState();

    _isObscured = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: widget.controller,
          initialValue: widget.initialValue,
          inputFormatters: widget.inputFormatters,
          focusNode: widget.focusNode,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onFieldSubmitted,
          validator: widget.validator,
          obscureText: _isObscured,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          maxLines: widget.maxLines,
          maxLength: widget.maxLength,
          onTap: widget.onTap,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.fgDefault,
          ),
          decoration: InputDecoration(
            isDense: true,
            labelText: widget.labelText,
            labelStyle: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.fgFaint,
            ),
            floatingLabelStyle: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.primary,
            ),
            hintText: widget.hintText,
            hintStyle: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.fgFaint,
            ),

            filled: true,
            fillColor: Colors.white,

            contentPadding:
                widget.contentPadding ??
                const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),

            prefixIcon: widget.prefixText != null
                ? Padding(
                    padding: const EdgeInsets.only(
                      left: 12,
                      right: 8,
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        widget.prefixText!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.fgDefault,
                        ),
                      ),
                    ),
                  )
                : widget.prefixIcon != null
                ? Padding(
                    padding: const EdgeInsets.only(
                      left: 12,
                      right: 8,
                    ),
                    child: Icon(
                      widget.prefixIcon,
                      size: 18,
                      color: const Color(0xFF6B7280),
                    ),
                  )
                : null,

            prefixIconConstraints: const BoxConstraints(
              minWidth: 20,
              minHeight: 20,
            ),

            suffixIcon: widget.obscureText
                ? IconButton(
                    onPressed: () {
                      setState(() {
                        _isObscured = !_isObscured;
                      });
                    },
                    icon: Icon(
                      _isObscured ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      size: 20,
                      color: const Color(0xFF6B7280),
                    ),
                  )
                : widget.suffixIcon,
            suffixIconConstraints: widget.suffixIconConstraints,

            enabledBorder: OutlineInputBorder(
              borderRadius: UIRadius.md,
              borderSide: const BorderSide(color: AppColors.borderStrong),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: UIRadius.md,
              borderSide: const BorderSide(color: AppColors.borderFocus),
            ),

            errorBorder: OutlineInputBorder(
              borderRadius: UIRadius.md,
              borderSide: const BorderSide(color: AppColors.danger),
            ),

            focusedErrorBorder: OutlineInputBorder(
              borderRadius: UIRadius.md,
              borderSide: const BorderSide(color: AppColors.danger),
            ),
          ),
        ),
      ],
    );
  }
}
