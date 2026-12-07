import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/asset_icons.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:secondary_sales/features/secondary_order/presentation/widgets/so_widgets.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// A product's trade offer, as a bottom sheet: what the offer is ("Buy 12 get 1"), its terms, and
/// where this order stands against it — what the line already earns, or how much more it needs.
class SoOfferSheet extends StatelessWidget {
  final SoProduct product;
  final ProductOffer offer;

  /// The product's line in the cart; null while it isn't in the order.
  final SoLine? line;

  const SoOfferSheet({super.key, required this.product, required this.offer, this.line});

  static Future<void> show(
    BuildContext context, {
    required SoProduct product,
    required ProductOffer offer,
    SoLine? line,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgDefault,
      shape: const RoundedRectangleBorder(borderRadius: UIRadius.sheetTop),
      builder: (_) => SoOfferSheet(product: product, offer: offer, line: line),
    );
  }

  /// Where the order stands against the offer, in one sentence.
  String _status(AppLocalizations l) {
    final base = product.basePack.name;
    final pieces = line?.pieces ?? 0;
    if (pieces <= 0) return l.soOfferNotInCart;

    if (offer.isFreeGoods) {
      final earned = (pieces / offer.forEach).floor() * offer.freeQty;
      if (earned > 0) return l.soOfferEarned(qtyText(earned), base);
      return l.soOfferNeedMore(qtyText(offer.forEach - pieces), base);
    }
    if (pieces >= offer.forEach) {
      return l.soOfferSaving(money(line!.gross * offer.percent / 100));
    }
    return l.soOfferNeedMore(qtyText(offer.forEach - pieces), base);
  }

  /// Whether the order already gets the offer.
  bool get _earned {
    final pieces = line?.pieces ?? 0;
    return pieces > 0 && pieces >= offer.forEach;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final base = product.basePack.name;
    final pieces = line?.pieces ?? 0;

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: UISpace.space2),
              width: UISpace.space10,
              height: UISpace.space1,
              decoration: const BoxDecoration(color: AppColors.borderDefault, borderRadius: UIRadius.pill),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space4, UISpace.space2, UISpace.space2),
            child: Row(
              children: [
                Container(
                  width: UISpace.space10,
                  height: UISpace.space10,
                  decoration: const BoxDecoration(color: AppColors.tradeOfferBg, borderRadius: UIRadius.md),
                  child: const Icon(Icons.card_giftcard_rounded, color: AppColors.warning700, size: UISpace.iconS),
                ),
                const SizedBox(width: UISpace.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HeadlineSmall(l.soOfferSheetTitle),
                      Caption(product.name, color: AppColors.fgMuted, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l.soClose,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, color: AppColors.fgMuted),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: UISpace.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DetailOfferNote(text: offerText(l, offer)),
                  const SizedBox(height: UISpace.space3),
                  DetailInfoCard(
                    rows: offer.isFreeGoods
                        ? [
                            (l.soOfferType, l.soOfferTypeFree),
                            (l.soOfferBuy, '${qtyText(offer.forEach)} $base'),
                            (l.soOfferGetFree, '${qtyText(offer.freeQty)} $base'),
                            (l.soOfferRepeats, l.soOfferRepeatsBody(qtyText(offer.forEach), base)),
                          ]
                        : [
                            (l.soOfferType, l.soOfferTypeDiscount),
                            (l.soOfferDiscountLabel, '${qtyText(offer.percent)}%'),
                            (l.soOfferMinQty, '${qtyText(offer.forEach)} $base'),
                          ],
                  ),
                  const SizedBox(height: UISpace.space3),
                  DashboardSectionCard(
                    title: l.soOfferInOrder,
                    trailingText: pieces > 0 ? '${qtyText(pieces)} $base' : null,
                    spacing: UISpace.space2,
                    children: [
                      DetailFooterNote(
                        icon: _earned ? AssetIcons.circleCheck : AssetIcons.info,
                        text: _status(l),
                        iconColor: _earned ? AppColors.success700 : AppColors.warning700,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(UISpace.paddingM),
            child: PrimaryButtonWidget(
              text: l.soClose,
              size: ButtonSize.lg,
              width: double.infinity,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}
