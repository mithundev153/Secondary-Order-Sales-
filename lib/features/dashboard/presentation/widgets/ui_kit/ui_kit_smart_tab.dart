import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/dashboard/presentation/widgets/ui_kit/ui_kit_section.dart';

/// The smart widgets (SmartButton, SmartTextField, SmartCard, …) in their states.
class UiKitSmartTab extends StatefulWidget {
  const UiKitSmartTab({super.key});

  @override
  State<UiKitSmartTab> createState() => _UiKitSmartTabState();
}

class _UiKitSmartTabState extends State<UiKitSmartTab> {
  final _formKey = GlobalKey<FormState>();

  Future<void> _fakeWork() => Future<void>.delayed(const Duration(seconds: 2));

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(UISpace.paddingM, 0, UISpace.paddingM, UISpace.space10),
      children: [
        const UiKitSection('3D depth (Smart3D)'),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('3D look'),
          subtitle: const Text('Smart3D.enabled — off gives every smart widget a flat look'),
          value: Smart3D.enabled,
          onChanged: (on) => setState(() => Smart3D.enabled = on),
        ),
        const SizedBox(height: UISpace.space2),
        Row(
          children: [
            for (final depth in SmartDepth.values) ...[
              Expanded(
                child: SmartCard(
                  depth: depth,
                  padding: const EdgeInsets.symmetric(vertical: UISpace.space5),
                  child: Center(child: Text(depth.name, style: text.labelLarge)),
                ),
              ),
              if (depth != SmartDepth.values.last) const SizedBox(width: UISpace.space3),
            ],
          ],
        ),
        const SizedBox(height: UISpace.space3),
        const Row(
          children: [
            SmartIconBadge(icon: Icons.shopping_bag_outlined),
            SizedBox(width: UISpace.space3),
            SmartIconBadge(icon: Icons.check_rounded, tone: SmartTone.success),
            SizedBox(width: UISpace.space3),
            SmartIconBadge(icon: Icons.warning_amber_rounded, tone: SmartTone.warning),
            SizedBox(width: UISpace.space3),
            SmartIconBadge(icon: Icons.close_rounded, tone: SmartTone.danger),
          ],
        ),

        const UiKitSection('Typography'),
        Text('Display 32', style: text.displayLarge),
        Text('Title — Plus Jakarta Sans', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        Text('বাংলা লেখা — Noto Sans Bengali', style: text.bodyLarge),
        Text('Body text reads like this, with comfortable line height.', style: text.bodyMedium),

        const UiKitSection('Buttons'),
        SmartButton.primary(label: 'Primary (async: tap me)', icon: Icons.bolt_rounded, onPressed: _fakeWork),
        const SizedBox(height: UISpace.space3),
        SmartButton.secondary(label: 'Secondary', onPressed: () {}),
        const SizedBox(height: UISpace.space3),
        SmartButton.outline(label: 'Outline', icon: Icons.filter_list_rounded, onPressed: () {}),
        const SizedBox(height: UISpace.space3),
        SmartButton.danger(label: 'Danger', icon: Icons.delete_outline_rounded, onPressed: () {}),
        const SizedBox(height: UISpace.space3),
        const SmartButton.primary(label: 'Disabled', onPressed: null),
        const SizedBox(height: UISpace.space3),
        Row(
          children: [
            SmartButton.ghost(label: 'Ghost', onPressed: () {}),
            const Spacer(),
            SmartButton(label: 'Small', size: SmartButtonSize.sm, expand: false, onPressed: () {}),
          ],
        ),

        const UiKitSection('Text fields'),
        Form(
          key: _formKey,
          child: Column(
            children: [
              const SmartTextField(
                label: 'Outlet name',
                hint: 'e.g. Rahim Store',
                prefixIcon: Icons.storefront_outlined,
                helper: 'As written on the signboard',
              ),
              const SizedBox(height: UISpace.space4),
              SmartTextField(
                label: 'Mobile',
                hint: '01XXXXXXXXX',
                prefixIcon: Icons.phone_outlined,
                isRequired: true,
                keyboardType: TextInputType.phone,
                validator: (v) => (v ?? '').length != 11 ? 'Enter an 11-digit mobile number' : null,
              ),
              const SizedBox(height: UISpace.space4),
              const SmartTextField(label: 'Password', prefixIcon: Icons.lock_outline_rounded, obscureText: true),
              const SizedBox(height: UISpace.space4),
              const SmartTextField(label: 'Price', prefixText: '৳ ', keyboardType: TextInputType.number),
              const SizedBox(height: UISpace.space4),
              SmartButton.outline(label: 'Validate', onPressed: () {
                  _formKey.currentState?.validate();
                }),
            ],
          ),
        ),

        const UiKitSection('Cards & list'),
        SmartCard(
          icon: Icons.shopping_bag_outlined,
          title: "Today's orders",
          subtitle: '12 orders · ৳ 48,250',
          action: 'See all',
          onAction: () => SmartToast.info(context, 'See all tapped'),
          child: const Wrap(
            spacing: UISpace.space2,
            runSpacing: UISpace.space2,
            children: [
              SmartStatusChip(label: 'Approved', tone: SmartTone.success),
              SmartStatusChip(label: 'Pending', tone: SmartTone.warning),
              SmartStatusChip(label: 'Rejected', tone: SmartTone.danger),
              SmartStatusChip(label: 'Draft'),
            ],
          ),
        ),
        const SizedBox(height: UISpace.space3),
        SmartCard(
          padding: EdgeInsets.zero,
          gap: 0,
          child: Column(
            children: [
              SmartListTile(
                icon: Icons.store_mall_directory_outlined,
                title: 'Rahim Store',
                subtitle: 'Bogura market · 2 km',
                value: '৳ 12,500',
                onTap: () {},
              ),
              SmartListTile(
                divider: true,
                icon: Icons.local_shipping_outlined,
                tone: SmartTone.info,
                title: 'Delivery #DL-0042',
                subtitle: 'Out for delivery',
                status: const SmartStatusChip(label: 'On the way', tone: SmartTone.info),
              ),
              SmartListTile(
                divider: true,
                icon: Icons.receipt_long_outlined,
                tone: SmartTone.warning,
                title: 'Invoice INV-1093',
                subtitle: 'Due in 3 days',
                onTap: () {},
              ),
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
          onTap: () => SmartToast.warning(context, 'Opening low stock…'),
        ),

        const UiKitSection('Dialogs & toasts'),
        SmartButton.outline(
          label: 'Confirm dialog',
          // A block body, so the button doesn't spin while the sheet is open.
          onPressed: () {
            SmartDialog.confirm(
              context: context,
              icon: Icons.logout_rounded,
              tone: SmartTone.danger,
              title: 'Log out?',
              message: "You'll need to sign in again to use the app.",
              confirmText: 'Log out',
              onConfirm: _fakeWork,
            );
          },
        ),
        const SizedBox(height: UISpace.space3),
        SmartButton.outline(
          label: 'Alert dialog',
          onPressed: () {
            SmartDialog.alert(
              context: context,
              title: 'Order submitted',
              message: 'Your order has been sent for approval.',
              icon: Icons.check_circle_outline_rounded,
              tone: SmartTone.success,
            );
          },
        ),
        const SizedBox(height: UISpace.space3),
        SmartButton.outline(
          label: 'Loader',
          onPressed: () => SmartDialog.loading(context: context, task: _fakeWork(), message: 'Saving…'),
        ),
        const SizedBox(height: UISpace.space3),
        Row(
          children: [
            Expanded(
              child: SmartButton.secondary(
                label: 'Success',
                size: SmartButtonSize.md,
                onPressed: () => SmartToast.success(context, 'Order saved'),
              ),
            ),
            const SizedBox(width: UISpace.space2),
            Expanded(
              child: SmartButton.secondary(
                label: 'Error',
                size: SmartButtonSize.md,
                onPressed: () => SmartToast.error(context, 'No internet connection'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
