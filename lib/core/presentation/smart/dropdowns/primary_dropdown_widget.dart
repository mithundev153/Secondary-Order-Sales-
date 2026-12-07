import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

class PrimaryDropdownWidget<T> extends StatelessWidget {
  const PrimaryDropdownWidget({
    super.key,
    this.labelText,
    this.hintText,
    this.prefixIcon,
    this.value,
    required this.items,
    this.onChanged,
    this.validator,
    this.enabled = true,
    this.isLoading = false,
    this.isRequired = false,
  });

  final String? labelText;
  final String? hintText;

  final IconData? prefixIcon;

  final T? value;

  final List<DropdownMenuItem<T>> items;

  final ValueChanged<T?>? onChanged;
  final String? Function(T?)? validator;

  final bool enabled;
  final bool isLoading;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null) ...[
          if (isRequired)
            RichText(
              text: TextSpan(
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.fgDefault,
                ),
                children: [
                  TextSpan(text: labelText!),
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(color: AppColors.danger),
                  ),
                ],
              ),
            )
          else
            Label(labelText!),
          const SizedBox(height: UISpace.space2),
        ],

        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          isDense: true,
          items: items,
          onChanged: enabled ? onChanged : null,
          validator: validator,
          icon: isLoading
              ? const SizedBox(
                  width: UISpace.space4,
                  height: UISpace.space4,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.fgMuted,
                  ),
                )
              : const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.fgMuted,
                ),
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.fgDefault,
          ),
          dropdownColor: Colors.white,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: theme.textTheme.bodyLarge?.copyWith(
              color: AppColors.fgFaint,
            ),

            filled: true,
            fillColor: Colors.white,

            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),

            prefixIcon: prefixIcon != null
                ? Padding(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 12,
                    ),
                    child: Icon(
                      prefixIcon,
                      size: 22,
                      color: const Color(0xFF6B7280),
                    ),
                  )
                : null,

            prefixIconConstraints: const BoxConstraints(
              minWidth: 24,
              minHeight: 24,
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: UIRadius.md,
              borderSide: const BorderSide(
                color: AppColors.borderStrong,
              ),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: UIRadius.md,
              borderSide: const BorderSide(
                color: AppColors.borderFocus,
              ),
            ),

            errorBorder: OutlineInputBorder(
              borderRadius: UIRadius.md,
              borderSide: const BorderSide(
                color: AppColors.danger,
              ),
            ),

            focusedErrorBorder: OutlineInputBorder(
              borderRadius: UIRadius.md,
              borderSide: const BorderSide(
                color: AppColors.danger,
              ),
            ),

            disabledBorder: OutlineInputBorder(
              borderRadius: UIRadius.md,
              borderSide: const BorderSide(
                color: AppColors.borderStrong,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
