import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

class TitleValueWidget extends StatelessWidget {
  const TitleValueWidget({
    super.key,
    required this.title,
    required this.value,
    this.titleColor,
    this.valueColor,
  });

  final String title;
  final String value;
  final Color? titleColor;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CaptionSmall(
          title.toUpperCase(),
          color: titleColor,
        ),
        SizedBox(height: UISpace.space1),
        Eyebrow(
          value,
          color: valueColor,
        ),
      ],
    );
  }
}
