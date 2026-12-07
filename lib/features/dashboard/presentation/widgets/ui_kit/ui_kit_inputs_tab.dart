import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/dashboard/presentation/widgets/ui_kit/ui_kit_section.dart';

/// The common buttons, fields, dropdowns, chips and badges.
class UiKitInputsTab extends StatefulWidget {
  const UiKitInputsTab({super.key});

  @override
  State<UiKitInputsTab> createState() => _UiKitInputsTabState();
}

class _UiKitInputsTabState extends State<UiKitInputsTab> {
  final _search = TextEditingController();
  String? _market = 'bogura';
  bool _filterOn = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const markets = [
      DropdownMenuItem(value: 'bogura', child: Text('Bogura market')),
      DropdownMenuItem(value: 'rajshahi', child: Text('Rajshahi market')),
      DropdownMenuItem(value: 'dhaka', child: Text('Dhaka market')),
    ];

    return UiKitList(
      children: [
        const UiKitSection('Buttons'),
        UiKitDemo('PrimaryButtonWidget', child: PrimaryButtonWidget(text: 'Primary', onPressed: () {})),
        UiKitDemo(
          'PrimaryButtonWidget(isLoading: true)',
          child: PrimaryButtonWidget(text: 'Loading', isLoading: true, onPressed: () {}),
        ),
        UiKitDemo('SecondaryButtonWidget', child: SecondaryButtonWidget(text: 'Secondary', onPressed: () {})),
        UiKitDemo('SoftButtonWidget', child: SoftButtonWidget(text: 'Soft', onPressed: () {})),
        UiKitDemo('GhostButtonWidget', child: GhostButtonWidget(text: 'Ghost', onPressed: () {})),
        UiKitDemo('DangerButtonWidget', child: DangerButtonWidget(text: 'Danger', onPressed: () {})),
        UiKitDemo(
          'IconButtonWidget (primary / secondary / ghost)',
          child: Row(
            children: [
              IconButtonWidget(icon: const Icon(Icons.add_rounded), onPressed: () {}),
              const SizedBox(width: UISpace.space3),
              IconButtonWidget(
                icon: const Icon(Icons.edit_outlined),
                variant: AppIconButtonVariant.secondary,
                onPressed: () {},
              ),
              const SizedBox(width: UISpace.space3),
              IconButtonWidget(
                icon: const Icon(Icons.more_horiz_rounded),
                variant: AppIconButtonVariant.ghost,
                shape: AppIconButtonShape.circle,
                onPressed: () {},
              ),
            ],
          ),
        ),
        UiKitDemo(
          'SearchFilterButton',
          child: Align(
            alignment: Alignment.centerLeft,
            child: SearchFilterButton(active: _filterOn, onTap: () => setState(() => _filterOn = !_filterOn)),
          ),
        ),
        UiKitDemo(
          'AppFloatingActionButton',
          child: Align(
            alignment: Alignment.centerLeft,
            child: AppFloatingActionButton(icon: Icons.add_rounded, label: 'New order', onPressed: () {}),
          ),
        ),

        const UiKitSection('Text fields'),
        const UiKitDemo(
          'PrimaryTextFieldWidget',
          child: PrimaryTextFieldWidget(labelText: 'Owner name', hintText: 'e.g. Rahim Uddin', isRequired: true),
        ),
        const UiKitDemo(
          'CompactTextFieldWidget',
          child: CompactTextFieldWidget(labelText: 'Quantity', hintText: '0', keyboardType: TextInputType.number),
        ),
        UiKitDemo(
          'SearchFieldWidget',
          child: SearchFieldWidget(controller: _search, hintText: 'Search outlets'),
        ),
        const UiKitDemo('OtpInputFieldWidget', child: OtpInputFieldWidget(length: 6)),

        const UiKitSection('Dropdowns'),
        UiKitDemo(
          'PrimaryDropdownWidget',
          child: PrimaryDropdownWidget<String>(
            labelText: 'Market',
            value: _market,
            items: markets,
            onChanged: (value) => setState(() => _market = value),
          ),
        ),
        UiKitDemo(
          'CompactDropdownWidget',
          child: CompactDropdownWidget<String>(
            labelText: 'Market',
            value: _market,
            items: markets,
            onChanged: (value) => setState(() => _market = value),
          ),
        ),

        const UiKitSection('Chips & badges'),
        UiKitDemo(
          'AppFilterChipBar / AppFilterChip',
          child: AppFilterChipBar(
            chips: [
              AppFilterChip(icon: Icons.storefront_outlined, label: 'Bogura', onRemove: () {}),
              AppFilterChip(icon: Icons.calendar_today_outlined, label: 'This week', onRemove: () {}),
            ],
            clearLabel: 'Clear all',
            onClearAll: () {},
          ),
        ),
        const UiKitDemo(
          'AppBadgeWidget (solid / outlined)',
          child: Wrap(
            spacing: UISpace.space2,
            children: [
              AppBadgeWidget(text: 'New'),
              AppBadgeWidget(text: 'Draft', variant: AppBadgeVariant.outlined),
              AppBadgeWidget(text: 'Paid', backgroundColor: AppColors.success50, textColor: AppColors.success700),
            ],
          ),
        ),
      ],
    );
  }
}
