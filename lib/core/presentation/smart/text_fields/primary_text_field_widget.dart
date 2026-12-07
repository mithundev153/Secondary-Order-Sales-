import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

class PrimaryTextFieldWidget extends StatefulWidget {
  const PrimaryTextFieldWidget({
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
    this.validator,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.maxLength,
    this.onTap,
    this.isRequired = false,
    this.contentPadding,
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
  final String? Function(String?)? validator;

  final bool obscureText;
  final bool enabled;
  final bool readOnly;

  final int maxLines;
  final int? maxLength;

  final VoidCallback? onTap;

  final bool isRequired;
  final EdgeInsetsGeometry? contentPadding;

  @override
  State<PrimaryTextFieldWidget> createState() => _PrimaryTextFieldWidgetState();
}

class _PrimaryTextFieldWidgetState extends State<PrimaryTextFieldWidget> {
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
        if (widget.labelText != null) ...[
          Row(
            children: [
              Expanded(
                child: widget.isRequired
                    ? RichText(
                        text: TextSpan(
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: AppColors.fgDefault,
                          ),
                          children: [
                            TextSpan(text: widget.labelText!),
                            const TextSpan(
                              text: ' *',
                              style: TextStyle(color: AppColors.danger),
                            ),
                          ],
                        ),
                      )
                    : Label(widget.labelText!),
              ),

              if (widget.optionalText != null)
                Caption(
                  widget.optionalText!,
                  color: AppColors.fgMuted,
                ),
            ],
          ),

          const SizedBox(height: UISpace.space2),
        ],

        TextFormField(
          controller: widget.controller,
          initialValue: widget.initialValue,
          inputFormatters: widget.inputFormatters,
          focusNode: widget.focusNode,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          onChanged: widget.onChanged,
          validator: widget.validator,
          obscureText: _isObscured,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          maxLines: widget.maxLines,
          maxLength: widget.maxLength,
          onTap: widget.onTap,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.fgDefault,
          ),
          decoration: InputDecoration(
            isDense: true,
            hintText: widget.hintText,
            hintStyle: theme.textTheme.bodyLarge?.copyWith(
              color: AppColors.fgFaint,
            ),

            filled: true,
            fillColor: Colors.white,

            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),

            prefixIcon: widget.prefixText != null
                ? Padding(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 8,
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        widget.prefixText!,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: AppColors.fgDefault,
                        ),
                      ),
                    ),
                  )
                : widget.prefixIcon != null
                ? Padding(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 12,
                    ),
                    child: Icon(
                      widget.prefixIcon,
                      size: 22,
                      color: const Color(0xFF6B7280),
                    ),
                  )
                : null,

            prefixIconConstraints: const BoxConstraints(
              minWidth: 24,
              minHeight: 24,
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
                      color: const Color(0xFF6B7280),
                    ),
                  )
                : null,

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
