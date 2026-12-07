import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/app_number_format.dart';
import 'package:secondary_sales/core/utils/asset_icons.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// A product's code, batch and MRP under its name on a line, wrapping as needed. Nothing at all
/// when none of them is known.
class DetailProductMeta extends StatelessWidget {
  final String code;
  final String? batch;
  final double? mrp;

  const DetailProductMeta({super.key, required this.code, this.batch, this.mrp});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final code = this.code.trim();
    final batch = this.batch?.trim() ?? '';
    final mrp = this.mrp;
    if (code.isEmpty && batch.isEmpty && mrp == null) return const SizedBox.shrink();

    return Wrap(
      spacing: UISpace.space1Half,
      runSpacing: UISpace.space0,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (code.isNotEmpty) Caption(code, color: AppColors.fgSoft),
        if (batch.isNotEmpty) _BatchChip(batch: batch),
        if (mrp != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Caption('·', color: AppColors.fgFaint),
              const SizedBox(width: UISpace.space1Half),
              Caption(l.orderDetailMrp('৳${AppNumberFormat.currency.format(mrp)}'), color: AppColors.fgMuted),
            ],
          ),
      ],
    );
  }
}

class _BatchChip extends StatelessWidget {
  final String batch;

  const _BatchChip({required this.batch});

  static const double _height = UISpace.space5;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Semantics(
      label: l.batchValue(batch),
      excludeSemantics: true,
      child: Container(
        height: _height,
        padding: const EdgeInsets.only(left: UISpace.space1, right: UISpace.space1Half),
        decoration: const BoxDecoration(color: AppColors.amber50, borderRadius: UIRadius.sm),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AssetSvgWidget(
              url: AssetIcons.layers,
              width: UISpace.space3,
              height: UISpace.space3,
              color: AppColors.amber700,
            ),
            const SizedBox(width: UISpace.space1),
            CaptionBold(batch, color: AppColors.amber700, maxLines: 1),
          ],
        ),
      ),
    );
  }
}
