import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/dashboard/presentation/widgets/ui_kit/ui_kit_section.dart';

/// The sync banner, the common dialogs, snackbars and brand images.
class UiKitFeedbackTab extends StatelessWidget {
  const UiKitFeedbackTab({super.key});

  @override
  Widget build(BuildContext context) {
    // Block bodies, so the buttons don't spin while a dialog is open.
    return UiKitList(
      children: [
        const UiKitSection('Offline & sync'),
        const UiKitDemo('SmartSyncBanner · offline', child: SmartSyncBanner(offline: true, pending: 3)),
        const UiKitDemo('SmartSyncBanner · syncing', child: SmartSyncBanner(offline: false, pending: 3, syncing: true)),
        UiKitDemo('SmartSyncBanner · failed', child: SmartSyncBanner(offline: false, failed: 2, onTap: () {})),
        const UiKitSection('Dialogs'),
        UiKitDemo(
          'ConfirmActionDialog.show',
          child: SmartButton.outline(
            label: 'Open',
            onPressed: () {
              ConfirmActionDialog.show(
                context: context,
                icon: Icons.delete_outline_rounded,
                title: 'Delete draft?',
                message: 'This draft order will be removed.',
                confirmText: 'Delete',
              );
            },
          ),
        ),
        UiKitDemo(
          'ActionResultDialog.show',
          child: SmartButton.outline(
            label: 'Open',
            onPressed: () {
              ActionResultDialog.show(
                context: context,
                icon: Icons.check_circle_outline_rounded,
                title: 'Order submitted',
                message: 'It has been sent for approval.',
              );
            },
          ),
        ),
        UiKitDemo(
          'AppErrorDialog.show',
          child: SmartButton.outline(
            label: 'Open',
            onPressed: () {
              AppErrorDialog.show(context: context, message: 'The server is having trouble. Try again later.');
            },
          ),
        ),
        UiKitDemo(
          'ExitConfirmationDialog.show',
          child: SmartButton.outline(
            label: 'Open',
            onPressed: () {
              ExitConfirmationDialog.show(context);
            },
          ),
        ),

        const UiKitSection('Snackbars'),
        UiKitDemo(
          'AppSnackBar.showSuccess / showWarning / showInfo',
          child: Row(
            children: [
              Expanded(
                child: SmartButton.secondary(
                  label: 'Success',
                  size: SmartButtonSize.md,
                  onPressed: () => AppSnackBar.showSuccess(context: context, message: 'Saved'),
                ),
              ),
              const SizedBox(width: UISpace.space2),
              Expanded(
                child: SmartButton.secondary(
                  label: 'Warning',
                  size: SmartButtonSize.md,
                  onPressed: () => AppSnackBar.showWarning(context: context, message: 'Stock is low'),
                ),
              ),
              const SizedBox(width: UISpace.space2),
              Expanded(
                child: SmartButton.secondary(
                  label: 'Info',
                  size: SmartButtonSize.md,
                  onPressed: () => AppSnackBar.showInfo(context: context, message: 'Sync finished'),
                ),
              ),
            ],
          ),
        ),

        const UiKitSection('Brand'),
        const UiKitDemo('AppLogo', child: Align(alignment: Alignment.centerLeft, child: AppLogo(width: 56))),
        const UiKitDemo('AppWordmark', child: Align(alignment: Alignment.centerLeft, child: AppWordmark(width: 140))),
        const UiKitDemo('NetworkStatusIndicatorWidget', child: Align(alignment: Alignment.centerLeft, child: NetworkStatusIndicatorWidget())),
        const UiKitDemo('SupportMessageWidget', child: SupportMessageWidget()),
      ],
    );
  }
}
