import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// One line in a v2 order's items card: the [thumb], the product [name] with its [meta] under it
/// and an optional [action] at the end, then the price [strip] and an optional [footer] under that,
/// such as how much of the line has been received. A hairline separates it from the line above.
class DetailLineTile extends StatelessWidget {
  /// Usually a `DetailProductThumb`; null when the line has no image to show.
  final Widget? thumb;
  final String name;

  /// Usually a `DetailProductMeta`.
  final Widget? meta;

  /// At the end of the name, e.g. a `DetailLinkAction` to change a free product.
  final Widget? action;

  /// Usually a `DetailPriceStrip`.
  final Widget strip;
  final Widget? footer;
  final bool isFirst;
  final bool isLast;

  const DetailLineTile({
    super.key,
    this.thumb,
    required this.name,
    this.meta,
    this.action,
    required this.strip,
    this.footer,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final image = thumb;
    final details = meta;
    final end = action;
    final below = footer;

    return Container(
      padding: EdgeInsets.only(top: UISpace.space3Half, bottom: isLast ? UISpace.space1 : UISpace.space3Half),
      decoration: isFirst
          ? null
          : const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.borderDefault)),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (image != null) ...[image, const SizedBox(width: UISpace.space3)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabelBold(name, color: AppColors.fgDefault),
                    if (details != null) ...[const SizedBox(height: UISpace.space1), details],
                  ],
                ),
              ),
              if (end != null) ...[const SizedBox(width: UISpace.space2), end],
            ],
          ),
          const SizedBox(height: UISpace.space2Half),
          strip,
          if (below != null) ...[const SizedBox(height: UISpace.space2Half), below],
        ],
      ),
    );
  }
}
