import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/auth/domain/entities/auth_user.dart';
import 'package:secondary_sales/features/dashboard/presentation/widgets/home/home_top_bar.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// The account sheet the avatar opens, in place of a side menu: who is signed in, their details,
/// and the language switch and log out.
abstract final class HomeAccountSheet {
  static Future<void> show({
    required BuildContext context,
    required AuthUser user,
    required VoidCallback onSwitchLanguage,
    required VoidCallback onLogout,
    VoidCallback? onOpenUiKit,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.scrim,
      builder: (sheet) {
        final l = AppLocalizations.of(sheet)!;
        final text = Theme.of(sheet).textTheme;

        void close(VoidCallback then) {
          Navigator.of(sheet).pop();
          then();
        }

        return Container(
          margin: const EdgeInsets.all(UISpace.space3),
          padding: EdgeInsets.fromLTRB(
            UISpace.paddingL,
            UISpace.space3,
            UISpace.paddingL,
            UISpace.paddingL + MediaQuery.paddingOf(sheet).bottom * 0.5,
          ),
          decoration: BoxDecoration(
            gradient: Smart3D.surface(AppColors.bgDefault),
            borderRadius: UIRadius.xxxl,
            boxShadow: Smart3D.shadow(SmartDepth.high),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: const BoxDecoration(color: AppColors.borderStrong, borderRadius: UIRadius.pill),
              ),
              const SizedBox(height: UISpace.space5),
              HomeAvatar(name: user.name, size: 72),
              const SizedBox(height: UISpace.space3),
              Text(
                user.name,
                textAlign: TextAlign.center,
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800, fontSize: 19),
              ),
              const SizedBox(height: UISpace.space2),
              SmartStatusChip(label: user.roleLabel, tone: SmartTone.brand),
              const SizedBox(height: UISpace.space5),
              SmartCard(
                depth: SmartDepth.low,
                padding: EdgeInsets.zero,
                gap: 0,
                child: Column(
                  children: [
                    SmartListTile(
                      icon: Icons.alternate_email_rounded,
                      title: l.dashboardAccountLogin,
                      subtitle: user.login.isEmpty ? '—' : user.login,
                    ),
                    if (user.phone.isNotEmpty)
                      SmartListTile(
                        divider: true,
                        icon: Icons.phone_outlined,
                        tone: SmartTone.info,
                        title: l.dashboardAccountPhone,
                        subtitle: user.phone,
                      ),
                    SmartListTile(
                      divider: true,
                      icon: Icons.translate_rounded,
                      tone: SmartTone.success,
                      title: l.switchLanguage,
                      subtitle: l.switchLanguageHint,
                      onTap: () => close(onSwitchLanguage),
                    ),
                    if (onOpenUiKit != null)
                      SmartListTile(
                        divider: true,
                        icon: Icons.view_in_ar_rounded,
                        tone: SmartTone.warning,
                        title: l.uiKitTitle,
                        subtitle: l.uiKitHint,
                        onTap: () => close(onOpenUiKit),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: UISpace.space5),
              SmartButton.danger(
                label: l.logout,
                icon: Icons.logout_rounded,
                onPressed: () => close(onLogout),
              ),
            ],
          ),
        );
      },
    );
  }
}
