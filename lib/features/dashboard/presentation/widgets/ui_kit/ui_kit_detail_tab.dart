import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/asset_icons.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/dashboard/presentation/widgets/ui_kit/ui_kit_section.dart';

/// The detail-page building blocks: hero chips and amount, info and summary cards, line tiles.
class UiKitDetailTab extends StatelessWidget {
  const UiKitDetailTab({super.key});

  static String _taka(double value) => '৳ ${value.toStringAsFixed(0)}';

  @override
  Widget build(BuildContext context) {
    return UiKitList(
      children: [
        const UiKitSection('Hero'),
        UiKitDemo(
          'DetailHeroAmount + DetailHeroChip (on the hero gradient)',
          child: ClipRRect(
            borderRadius: UIRadius.xl,
            child: Stack(
              children: [
                const Positioned.fill(child: DashboardHeaderGradient()),
                Padding(
                  padding: const EdgeInsets.all(UISpace.space4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Wrap(
                        spacing: UISpace.space2,
                        children: [
                          DetailHeroChip(
                            label: 'SO-00042',
                            icon: AssetIcons.receipt,
                            fill: AppColors.brand50,
                            ink: AppColors.brand700,
                          ),
                          DetailHeroChip(
                            label: 'Approved',
                            icon: AssetIcons.circleCheck,
                            fill: AppColors.success50,
                            ink: AppColors.success700,
                          ),
                        ],
                      ),
                      const SizedBox(height: UISpace.space3),
                      DetailHeroAmount(label: 'Grand total', amount: 12500, format: _taka, date: DateTime(2026, 12, 2)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        UiKitDemo(
          'DetailHeroPartyCard',
          child: DetailHeroPartyCard(icon: AssetIcons.storefront, name: 'Rahim Store', subtitle: 'Bogura market', onCall: () {}),
        ),

        const UiKitSection('Cards'),
        const UiKitDemo(
          'DetailInfoCard',
          child: DetailInfoCard(rows: [('Order', 'SO-00042'), ('Date', '02 Dec 2026'), ('Delivery', 'Tomorrow')]),
        ),
        const UiKitDemo(
          'DetailPaymentSummaryCard',
          child: DetailPaymentSummaryCard(
            title: 'Payment',
            rows: [
              DetailSummaryRow(label: 'Subtotal', value: '৳ 12,800'),
              DetailSummaryRow(label: 'Discount', value: '− ৳ 300', valueColor: AppColors.success),
            ],
            totalLabel: 'Total',
            total: '৳ 12,500',
          ),
        ),
        const UiKitDemo('DetailNoteCard', child: DetailNoteCard(title: 'Note', note: 'Deliver before 11 am, shop closes at noon.')),
        UiKitDemo(
          'DetailContactsCard',
          child: DetailContactsCard(
            title: 'Contacts',
            rows: [
              DetailContactRow(
                avatar: const DetailInitialsAvatar(name: 'Rahim Uddin'),
                label: 'Owner',
                value: 'Rahim Uddin',
                trailing: IconButton(onPressed: () {}, icon: const Icon(Icons.call_outlined)),
              ),
            ],
          ),
        ),

        const UiKitSection('Lines'),
        const UiKitDemo(
          'DetailLineTile + DetailPriceStrip + DetailUnitChips',
          child: DetailLineTile(
            name: 'SAM-Bond Super Glue, 40 GM',
            meta: DetailUnitChips(labels: ['Pcs', 'Box of 24']),
            strip: DetailPriceStrip(quantity: '24 Pcs', rate: '৳ 25', total: '৳ 600'),
            isFirst: true,
            isLast: true,
          ),
        ),
        const UiKitDemo('DetailDiscountBadge', child: Align(alignment: Alignment.centerLeft, child: DetailDiscountBadge(text: '10% off'))),
        const UiKitDemo('DetailOfferNote', child: DetailOfferNote(text: 'Buy 10, get 1 free')),
        const UiKitDemo('DetailFooterNote', child: DetailFooterNote(icon: AssetIcons.info, text: 'Prices include VAT.')),
        UiKitDemo('DetailLinkAction', child: DetailLinkAction(text: 'View all products', onTap: () {})),
      ],
    );
  }
}
