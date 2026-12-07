import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_section_card.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A note left on an order — what the salesperson wrote when they placed it — on a v2 detail card:
/// a [title], then the note as a quote, set off by an accent rule on its left. Line breaks are kept
/// and the text can be selected and copied.
class DetailNoteCard extends StatelessWidget {
  final String title;
  final String note;

  const DetailNoteCard({super.key, required this.title, required this.note});

  /// The width of the accent rule beside the note.
  static const double _ruleWidth = UISpace.space0 + UISpace.hairline;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.fgSoft);

    return DashboardSectionCard(
      title: title,
      spacing: UISpace.space3,
      children: [
        ClipRRect(
          borderRadius: UIRadius.md,
          child: ColoredBox(
            color: AppColors.bg,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(width: _ruleWidth, child: ColoredBox(color: AppColors.primary)),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(UISpace.space3),
                      child: SelectableText(note.trim(), style: style),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
