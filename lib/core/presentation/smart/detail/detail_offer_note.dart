import 'package:flutter/material.dart';
import 'package:job_play/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:job_play/core/presentation/smart/texts/bodys.dart';
import 'package:job_play/core/theme/app_colors.dart';
import 'package:job_play/core/utils/asset_icons.dart';
import 'package:job_play/core/utils/ui_spacing.dart';

/// A green note with a gift beside it — what an order's offers are worth to the outlet — under a
/// payment summary's total.
class DetailOfferNote extends StatelessWidget {
  final String text;

  const DetailOfferNote({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space2Half),
      decoration: const BoxDecoration(color: AppColors.success50, borderRadius: UIRadius.lg),
      child: Row(
        children: [
          const AssetSvgWidget(
            url: AssetIcons.gift,
            width: UISpace.space4,
            height: UISpace.space4,
            color: AppColors.success700,
          ),
          const SizedBox(width: UISpace.space2),
          Expanded(child: Caption(text, color: AppColors.success700)),
        ],
      ),
    );
  }
}
