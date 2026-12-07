import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/card/app_card_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// Identity card at the top of an order review screen.
///
/// Pure presentation: it takes primitives only, so every role's review screen
/// (secondary sales, distributor primary sales) can render the same header
/// without pulling in another feature's entities.
///
/// [fallbackName] is rendered when [outletName] is empty — pass a localized
/// string, this widget does no localization of its own.
class HeadingCardWidget extends StatelessWidget {
  final String outletName;
  final String address;
  final String? fallbackName;

  /// The glyph in the leading circle. Defaults to a storefront, since most
  /// screens using this card head an outlet; screens heading something else
  /// (a claim, a receipt) pass their own.
  final IconData icon;

  /// Rendered at the end of the row — an order-status badge on a screen showing
  /// an order that already exists. Screens reviewing an unplaced order, which
  /// has no status yet, pass nothing.
  final Widget? trailing;

  const HeadingCardWidget({
    super.key,
    required this.outletName,
    required this.address,
    this.fallbackName,
    this.icon = Icons.store_outlined,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return AppCardWidget(
      hasBorder: true,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(UISpace.space2),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(width: UISpace.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Label(outletName.isNotEmpty ? outletName : fallbackName),
                if (address.isNotEmpty) ...[
                  const SizedBox(height: UISpace.space1),
                  Caption(
                    address,
                    color: AppColors.fgMuted,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 4,
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: UISpace.space2),
            trailing!,
          ],
        ],
      ),
    );
  }
}
