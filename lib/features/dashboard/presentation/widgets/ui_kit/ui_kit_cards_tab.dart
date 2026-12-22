import 'package:flutter/material.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/dashboard/presentation/widgets/ui_kit/ui_kit_section.dart';

class UiKitCardsTab extends StatelessWidget {
  const UiKitCardsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return UiKitList(
      children: [
        const UiKitSection('Cards'),
        const UiKitDemo(
          'AppCardWidget',
          child: AppCardWidget(child: BodySmall('A plain card for anything: padding, radius and border built in.')),
        ),
        UiKitDemo(
          'StatCardWidget',
          child: StatCardWidget(
            icon: const Icon(Icons.shopping_bag_outlined, color: AppColors.primary),
            iconColor: AppColors.primary,
            titleWidget: const TitleSmall('৳ 48,250'),
            subtitleWidget: const Caption('12 orders'),
            label: 'Today',
            onTap: () {},
          ),
        ),
        const UiKitDemo(
          'HeadingCardWidget',
          child: HeadingCardWidget(outletName: 'Rahim Store', address: 'Station Road, Bogura'),
        ),
        const UiKitDemo(
          'GroupedCardWidget + TitleValueWidget',
          child: GroupedCardWidget(
            children: [
              TitleValueWidget(title: 'Order', value: 'SO-00042'),
              TitleValueWidget(title: 'Date', value: '02 Dec 2026'),
              TitleValueWidget(title: 'Total', value: '৳ 12,500'),
            ],
          ),
        ),
        const UiKitDemo(
          'ReviewInfoGridWidget',
          child: ReviewInfoGridWidget(
            items: [
              ReviewInfoIGridItem(icon: Icons.inventory_2_outlined, value: '24', label: 'Products'),
              ReviewInfoIGridItem(icon: Icons.payments_outlined, value: '৳ 12.5k', label: 'Total'),
              ReviewInfoIGridItem(icon: Icons.local_offer_outlined, value: '৳ 300', label: 'Discount'),
            ],
          ),
        ),
        UiKitDemo(
          'DashedBorderContainer',
          child: DashedBorderContainer(
            padding: const EdgeInsets.all(UISpace.space4),
            child: const Center(child: Caption('Tap to add a photo')),
          ),
        ),

        const UiKitSection('Tiles'),
        UiKitDemo(
          'ColorfulActionTile',
          child: ColorfulActionTile(
            icon: Icons.add_business_outlined,
            iconColor: AppColors.primary,
            label: 'Add outlet',
            subtitle: 'Register a new shop',
            onTap: () {},
          ),
        ),
        UiKitDemo(
          'ProfileActionTile',
          child: ProfileActionTile(icon: Icons.lock_outline_rounded, label: 'Change password', onTap: () {}),
        ),

        const UiKitSection('Text styles'),
        const UiKitDemo('DisplayLarge', child: DisplayLarge('৳ 1,24,500')),
        const UiKitDemo('HeadlineLarge', child: HeadlineLarge('Headline large')),
        const UiKitDemo('HeadlineMedium', child: HeadlineMedium('Headline medium')),
        const UiKitDemo('HeadlineSmall', child: HeadlineSmall('Headline small')),
        const UiKitDemo('HeadlineExtraSmall', child: HeadlineExtraSmall('Headline extra small')),
        const UiKitDemo('TitleLarge', child: TitleLarge('Title large')),
        const UiKitDemo('TitleSmall', child: TitleSmall('Title small')),
        const UiKitDemo('BodyLarge', child: BodyLarge('Body large — for reading')),
        const UiKitDemo('BodySmall', child: BodySmall('Body small — for secondary text')),
        const UiKitDemo(
          'Label / LabelBold',
          child: Row(children: [Label('Label'), SizedBox(width: 12), LabelBold('Bold')]),
        ),
        const UiKitDemo(
          'Caption / CaptionBold / CaptionSmall',
          child: Row(
            children: [
              Caption('Caption'),
              SizedBox(width: 12),
              CaptionBold('Bold'),
              SizedBox(width: 12),
              CaptionSmall('Small'),
            ],
          ),
        ),
        const UiKitDemo(
          'Eyebrow / Overline',
          child: Row(children: [Eyebrow('Eyebrow'), SizedBox(width: 12), Overline('Overline')]),
        ),

        const UiKitSection('Progress'),
        const UiKitDemo(
          'AnimatedProgressBarWidget',
          child: AnimatedProgressBarWidget(value: 0.64, activeColor: AppColors.primary, trackColor: AppColors.steel100),
        ),
        const UiKitDemo(
          'CircularProgressWidget',
          child: Align(alignment: Alignment.centerLeft, child: CircularProgressWidget(progress: 0.72)),
        ),

        const UiKitSection('Loading skeletons'),
        const UiKitDemo('SkeletonListTile', child: SkeletonListTile()),
        const UiKitDemo('SkeletonLines', child: SkeletonLines()),
        const UiKitDemo('SkeletonStatRow', child: SkeletonStatRow()),
        const UiKitDemo('SkeletonCard.list', child: SkeletonCard.list()),
        const UiKitDemo('SkeletonBarChart', child: SkeletonBarChart()),
      ],
    );
  }
}
