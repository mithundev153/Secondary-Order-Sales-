import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// The dropdown counterpart to `CompactTextFieldWidget`: same dense metrics,
/// border treatment and typography, so the two line up when they share a row.
///
/// Reach for `PrimaryDropdownWidget` instead when the field stands on its own
/// in a form and wants the roomier default height.
class CompactDropdownWidget<T> extends StatelessWidget {
  const CompactDropdownWidget({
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
    this.contentPadding,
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

  final EdgeInsetsGeometry? contentPadding;

  /// Tuned so this lands at exactly `CompactTextFieldWidget`'s height when the
  /// two share a row. It is 2px tighter than that widget's own padding because
  /// a dense [DropdownButton]'s content is 24px tall against the text field's
  /// 20px line — same box, different innards.
  static const EdgeInsetsGeometry _defaultContentPadding = EdgeInsets.symmetric(
    horizontal: UISpace.space3,
    vertical: UISpace.space2,
  );

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: UIRadius.md,
    borderSide: BorderSide(color: color),
  );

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
                style: theme.textTheme.labelLarge?.copyWith(color: AppColors.fgDefault),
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
          // FormField reads initialValue only on mount, so without this the
          // field would ignore a value changed from outside (a cleared filter,
          // a reset button). Re-keying rebinds it to the incoming value.
          key: ValueKey<T?>(value),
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
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.fgMuted),
                )
              : const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: UISpace.iconS,
                  color: AppColors.fgMuted,
                ),
          style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.fgDefault),
          dropdownColor: AppColors.bgDefault,
          decoration: InputDecoration(
            isDense: true,
            hintText: hintText,
            hintStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.fgFaint),

            filled: true,
            fillColor: AppColors.bgDefault,

            contentPadding: contentPadding ?? _defaultContentPadding,

            prefixIcon: prefixIcon != null
                ? Padding(
                    padding: const EdgeInsets.only(left: UISpace.space3, right: UISpace.space2),
                    child: Icon(prefixIcon, size: 18, color: AppColors.fgMuted),
                  )
                : null,

            prefixIconConstraints: const BoxConstraints(minWidth: 20, minHeight: 20),

            enabledBorder: _border(AppColors.borderStrong),
            focusedBorder: _border(AppColors.borderFocus),
            errorBorder: _border(AppColors.danger),
            focusedErrorBorder: _border(AppColors.danger),
            disabledBorder: _border(AppColors.borderStrong),
          ),
        ),
      ],
    );
  }
}
