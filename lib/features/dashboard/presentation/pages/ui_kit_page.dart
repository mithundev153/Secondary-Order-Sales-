import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/features/dashboard/presentation/widgets/ui_kit/ui_kit_cards_tab.dart';
import 'package:secondary_sales/features/dashboard/presentation/widgets/ui_kit/ui_kit_dashboard_tab.dart';
import 'package:secondary_sales/features/dashboard/presentation/widgets/ui_kit/ui_kit_depth_tab.dart';
import 'package:secondary_sales/features/dashboard/presentation/widgets/ui_kit/ui_kit_detail_tab.dart';
import 'package:secondary_sales/features/dashboard/presentation/widgets/ui_kit/ui_kit_feedback_tab.dart';
import 'package:secondary_sales/features/dashboard/presentation/widgets/ui_kit/ui_kit_inputs_tab.dart';
import 'package:secondary_sales/features/dashboard/presentation/widgets/ui_kit/ui_kit_smart_tab.dart';

/// The whole UI kit (`core/presentation/smart/`) live, one tab per group, each widget under its
/// class name so it is easy to find and copy. Developers only (the drawer hides it in production),
/// so its text is not translated.
class UiKitPage extends StatelessWidget {
  const UiKitPage({super.key});

  static const _tabs = <(String, Widget)>[
    ('3D', UiKitDepthTab()),
    ('Smart', UiKitSmartTab()),
    ('Inputs', UiKitInputsTab()),
    ('Cards & text', UiKitCardsTab()),
    ('Dashboard', UiKitDashboardTab()),
    ('Detail', UiKitDetailTab()),
    ('Dialogs', UiKitFeedbackTab()),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: SmartAppBar(
          title: 'Smart UI kit',
          subtitle: '3D smart widgets and every common widget, live',
          actions: [
            SmartIconButton(
              icon: Icons.notifications_none_rounded,
              badge: 3,
              onPressed: () => SmartToast.info(context, 'You have 3 notifications'),
            ),
          ],
        ),
        body: Column(
          children: [
            Material(
              color: AppColors.bgDefault,
              child: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.fgMuted,
                indicatorColor: AppColors.primary,
                dividerColor: AppColors.borderDefault,
                labelStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                tabs: [for (final (label, _) in _tabs) Tab(text: label)],
              ),
            ),
            Expanded(child: TabBarView(children: [for (final (_, tab) in _tabs) tab])),
          ],
        ),
      ),
    );
  }
}
