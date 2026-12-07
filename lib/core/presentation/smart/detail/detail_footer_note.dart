import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A small icon and a line of muted text in a `DetailStickyFooter` — why the order is locked, or a
/// heads-up about what submitting will ask.
class DetailFooterNote extends StatelessWidget {
  final String icon;
  final String text;
  final Color iconColor;

  const DetailFooterNote({super.key, required this.icon, required this.text, this.iconColor = AppColors.fgMuted});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: UISpace.hairline),
          child: AssetSvgWidget(url: icon, width: UISpace.iconXs, height: UISpace.iconXs, color: iconColor),
        ),
        const SizedBox(width: UISpace.space2),
        Expanded(child: Caption(text, color: AppColors.fgSoft)),
      ],
    );
  }
}
