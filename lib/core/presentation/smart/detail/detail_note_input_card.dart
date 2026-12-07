import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_section_card.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/asset_icons.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A free-text note to send with an order, on a v2 detail card: a [title] with a muted [badge]
/// such as "Optional", a soft multi-line field, then who will read it and how much room is left.
///
/// Owns only its `TextEditingController`; every change goes out through [onChanged], so the cubit
/// behind the page keeps the text.
class DetailNoteInputCard extends StatefulWidget {
  final String title;
  final String? badge;
  final String hintText;

  /// A muted line under the field, e.g. who the note reaches.
  final String? helperText;
  final String initialValue;
  final int maxLength;
  final ValueChanged<String> onChanged;

  const DetailNoteInputCard({
    super.key,
    required this.title,
    this.badge,
    required this.hintText,
    this.helperText,
    this.initialValue = '',
    required this.maxLength,
    required this.onChanged,
  });

  @override
  State<DetailNoteInputCard> createState() => _DetailNoteInputCardState();
}

class _DetailNoteInputCardState extends State<DetailNoteInputCard> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialValue);

  /// Past this share of [DetailNoteInputCard.maxLength] the counter turns amber.
  static const double _nearLimit = 0.9;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: UIRadius.md,
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final helper = widget.helperText;

    return DashboardSectionCard(
      title: widget.title,
      trailingText: widget.badge,
      spacing: UISpace.space3,
      children: [
        TextField(
          controller: _controller,
          onChanged: widget.onChanged,
          onTapOutside: (_) => FocusScope.of(context).unfocus(),
          inputFormatters: [LengthLimitingTextInputFormatter(widget.maxLength)],
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          textCapitalization: TextCapitalization.sentences,
          minLines: 3,
          maxLines: 6,
          cursorColor: AppColors.primary,
          style: textTheme.bodyLarge?.copyWith(color: AppColors.fgDefault),
          decoration: InputDecoration(
            isDense: true,
            hintText: widget.hintText,
            hintMaxLines: 3,
            hintStyle: textTheme.bodySmall?.copyWith(color: AppColors.fgFaint),
            filled: true,
            fillColor: AppColors.bg,
            contentPadding: const EdgeInsets.all(UISpace.space3),
            enabledBorder: _border(AppColors.borderDefault),
            focusedBorder: _border(AppColors.borderFocus),
          ),
        ),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) {
            final length = value.text.characters.length;
            final nearLimit = length >= widget.maxLength * _nearLimit;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (helper != null) ...[
                  const AssetSvgWidget(
                    url: AssetIcons.info,
                    width: UISpace.iconSm,
                    height: UISpace.iconSm,
                    color: AppColors.fgMuted,
                  ),
                  const SizedBox(width: UISpace.space1Half),
                  Expanded(child: Caption(helper, color: AppColors.fgMuted)),
                ] else
                  const Spacer(),
                const SizedBox(width: UISpace.space3),
                Caption(
                  '$length/${widget.maxLength}',
                  color: nearLimit ? AppColors.warning700 : AppColors.fgMuted,
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
