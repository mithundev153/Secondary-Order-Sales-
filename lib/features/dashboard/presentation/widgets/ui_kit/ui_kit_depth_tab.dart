import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/dashboard/presentation/widgets/ui_kit/ui_kit_section.dart';

/// The 3D look on every smart widget, with a switch to compare it against flat. Press things:
/// buttons and cards sink in, a field rises when focused.
class UiKitDepthTab extends StatefulWidget {
  const UiKitDepthTab({super.key});

  @override
  State<UiKitDepthTab> createState() => _UiKitDepthTabState();
}

class _UiKitDepthTabState extends State<UiKitDepthTab> {
  Future<void> _fakeWork() => Future<void>.delayed(const Duration(seconds: 2));

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return UiKitList(
      children: [
        const SizedBox(height: UISpace.space4),
        // The switch: everything below redraws flat or 3D.
        SmartCard(
          depth: SmartDepth.high,
          accent: Smart3D.enabled ? SmartTone.brand : SmartTone.neutral,
          child: Row(
            children: [
              SmartIconBadge(
                icon: Smart3D.enabled ? Icons.view_in_ar_rounded : Icons.crop_square_rounded,
                tone: Smart3D.enabled ? SmartTone.brand : SmartTone.neutral,
              ),
              const SizedBox(width: UISpace.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Smart3D.enabled ? '3D is ON' : '3D is OFF (flat)',
                      style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Flip it, or slide the intensity, and watch every widget change',
                      style: text.labelMedium?.copyWith(color: AppColors.fgMuted),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: Smart3D.enabled,
                onChanged: (on) => setState(() => Smart3D.enabled = on),
              ),
            ],
          ),
        ),
        const SizedBox(height: UISpace.space3),
        // How strong the 3D is. Pick a level here, then set it in main().
        SmartCard(
          depth: SmartDepth.low,
          title: 'Intensity: ${(Smart3D.intensity * 100).round()}%',
          subtitle: 'main():  Smart3D.intensity = ${Smart3D.intensity.toStringAsFixed(2)};',
          child: Slider.adaptive(
            value: Smart3D.intensity,
            divisions: 20,
            onChanged: Smart3D.enabled ? (value) => setState(() => Smart3D.intensity = value) : null,
          ),
        ),

        const UiKitSection('Depth levels · SmartDepth'),
        Row(
          children: [
            for (final depth in SmartDepth.values) ...[
              Expanded(
                child: SmartCard(
                  depth: depth,
                  onTap: () {},
                  padding: const EdgeInsets.symmetric(vertical: UISpace.space6),
                  child: Column(
                    children: [
                      Text(depth.name, style: text.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                      Text('tap me', style: text.labelSmall?.copyWith(color: AppColors.fgFaint)),
                    ],
                  ),
                ),
              ),
              if (depth != SmartDepth.values.last) const SizedBox(width: UISpace.space3),
            ],
          ],
        ),

        const UiKitSection('Buttons · press and hold — they sink into their lip'),
        SmartButton.primary(label: 'Primary (tap: 2s loading)', icon: Icons.bolt_rounded, onPressed: _fakeWork),
        const SizedBox(height: UISpace.space3),
        Row(
          children: [
            Expanded(child: SmartButton.secondary(label: 'Secondary', size: SmartButtonSize.md, onPressed: () {})),
            const SizedBox(width: UISpace.space3),
            Expanded(child: SmartButton.outline(label: 'Outline', size: SmartButtonSize.md, onPressed: () {})),
          ],
        ),
        const SizedBox(height: UISpace.space3),
        Row(
          children: [
            Expanded(child: SmartButton.danger(label: 'Danger', size: SmartButtonSize.md, onPressed: () {})),
            const SizedBox(width: UISpace.space3),
            const Expanded(child: SmartButton.primary(label: 'Disabled', size: SmartButtonSize.md, onPressed: null)),
          ],
        ),
        const SizedBox(height: UISpace.space4),
        Row(
          children: [
            SmartIconButton(icon: Icons.search_rounded, onPressed: () {}),
            const SizedBox(width: UISpace.space3),
            SmartIconButton(icon: Icons.notifications_none_rounded, badge: 5, onPressed: () {}),
            const SizedBox(width: UISpace.space3),
            SmartIconButton(icon: Icons.favorite_border_rounded, tone: SmartTone.danger, onPressed: () {}),
            const SizedBox(width: UISpace.space3),
            SmartIconButton(icon: Icons.add_rounded, tone: SmartTone.brand, onPressed: () {}),
          ],
        ),

        const UiKitSection('Text field · pressed in at rest, rises when focused'),
        const SmartTextField(label: 'Tap here', hint: 'Watch it rise', prefixIcon: Icons.touch_app_outlined),

        const UiKitSection('Badges & chips'),
        const Row(
          children: [
            SmartIconBadge(icon: Icons.shopping_bag_outlined, size: 48),
            SizedBox(width: UISpace.space3),
            SmartIconBadge(icon: Icons.check_rounded, tone: SmartTone.success, size: 48),
            SizedBox(width: UISpace.space3),
            SmartIconBadge(icon: Icons.schedule_rounded, tone: SmartTone.warning, size: 48),
            SizedBox(width: UISpace.space3),
            SmartIconBadge(icon: Icons.close_rounded, tone: SmartTone.danger, size: 48),
          ],
        ),
        const SizedBox(height: UISpace.space3),
        const Wrap(
          spacing: UISpace.space2,
          runSpacing: UISpace.space2,
          children: [
            SmartStatusChip(label: 'Approved', tone: SmartTone.success),
            SmartStatusChip(label: 'Pending', tone: SmartTone.warning),
            SmartStatusChip(label: 'Rejected', tone: SmartTone.danger),
            SmartStatusChip(label: 'On the way', tone: SmartTone.info),
          ],
        ),

        const UiKitSection('Cards · tap one, it presses in'),
        SmartCard(
          icon: Icons.shopping_bag_outlined,
          title: "Today's orders",
          subtitle: '12 orders · ৳ 48,250',
          action: 'See all',
          onAction: () {},
          onTap: () {},
          child: const Wrap(
            spacing: UISpace.space2,
            children: [
              SmartStatusChip(label: '8 approved', tone: SmartTone.success),
              SmartStatusChip(label: '4 pending', tone: SmartTone.warning),
            ],
          ),
        ),
        const SizedBox(height: UISpace.space3),
        SmartCard(
          accent: SmartTone.danger,
          icon: Icons.warning_amber_rounded,
          iconTone: SmartTone.danger,
          title: 'Stock running low',
          subtitle: '3 products below their minimum',
          onTap: () {},
        ),

        const UiKitSection('Common widgets · now 3D through Smart3DBox'),
        PrimaryButtonWidget(text: 'PrimaryButtonWidget', onPressed: () {}),
        const SizedBox(height: UISpace.space3),
        Row(
          children: [
            Expanded(child: SecondaryButtonWidget(text: 'Secondary', onPressed: () {})),
            const SizedBox(width: UISpace.space3),
            Expanded(child: DangerButtonWidget(text: 'Danger', onPressed: () {})),
          ],
        ),
        const SizedBox(height: UISpace.space3),
        SoftButtonWidget(text: 'SoftButtonWidget', onPressed: () {}),
        const SizedBox(height: UISpace.space3),
        AppCardWidget(onTap: () {}, child: const BodySmall('AppCardWidget — tap it')),
        const SizedBox(height: UISpace.space3),
        const DashboardTintTile(tone: DashboardTone.teal, child: LabelBold('DashboardTintTile')),
        const SizedBox(height: UISpace.space3),
        const DashboardSectionCard(
          title: 'DashboardSectionCard',
          trailingText: 'KPI & detail cards use it',
          children: [BodySmall('Every detail info / payment / contacts card sits on this.')],
        ),
        const SizedBox(height: UISpace.space3),
        Wrap(
          spacing: UISpace.space2,
          runSpacing: UISpace.space2,
          children: [
            const AppBadgeWidget(text: 'AppBadge'),
            AppFilterChip(icon: Icons.storefront_outlined, label: 'AppFilterChip', onRemove: () {}),
            IconButtonWidget(icon: const Icon(Icons.add_rounded), onPressed: () {}),
          ],
        ),

        const UiKitSection('Floating · dialog & toast (SmartDepth.high)'),
        Row(
          children: [
            Expanded(
              child: SmartButton.outline(
                label: 'Dialog',
                size: SmartButtonSize.md,
                onPressed: () {
                  SmartDialog.confirm(
                    context: context,
                    icon: Icons.logout_rounded,
                    tone: SmartTone.danger,
                    title: 'Log out?',
                    message: "You'll need to sign in again to use the app.",
                    confirmText: 'Log out',
                  );
                },
              ),
            ),
            const SizedBox(width: UISpace.space3),
            Expanded(
              child: SmartButton.outline(
                label: 'Toast',
                size: SmartButtonSize.md,
                onPressed: () => SmartToast.success(context, 'Order saved'),
              ),
            ),
          ],
        ),
        const SizedBox(height: UISpace.space4),
        const SizedBox(height: 280, child: SmartEmptyState(icon: Icons.inventory_2_outlined)),
      ],
    );
  }
}
