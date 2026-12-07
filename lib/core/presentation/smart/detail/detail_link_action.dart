import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A text link at the end of a v2 detail row — "Call", "Change" — with a comfortable tap area.
class DetailLinkAction extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const DetailLinkAction({super.key, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: UISpace.space2, horizontal: UISpace.space1),
          child: LabelBold(text, color: AppColors.primary),
        ),
      ),
    );
  }
}
