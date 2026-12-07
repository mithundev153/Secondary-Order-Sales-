import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_section_card.dart';
import 'package:secondary_sales/core/presentation/smart/detail/detail_divided_list.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// An order's particulars as label–value rows — its number, dates, status, source, notes — on a
/// v2 detail card with no title.
class DetailInfoCard extends StatelessWidget {
  /// Each row's label, then its value.
  final List<(String, String)> rows;

  const DetailInfoCard({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    return DashboardSectionCard(
      spacing: 0,
      children: [
        DetailDividedList(
          spacing: UISpace.space2Half,
          children: [
            for (final (label, value) in rows)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BodySmall(label, color: AppColors.fgMuted),
                  const SizedBox(width: UISpace.space3),
                  Expanded(
                    child: LabelBold(value, color: AppColors.fgDefault, align: TextAlign.right),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
