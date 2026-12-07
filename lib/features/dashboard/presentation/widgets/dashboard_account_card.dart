import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/auth/domain/entities/auth_user.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// Who is signed in: login, role and phone, as the login API returned them.
class DashboardAccountCard extends StatelessWidget {
  final AuthUser user;

  const DashboardAccountCard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return SmartCard(
      padding: EdgeInsets.zero,
      gap: 0,
      child: Column(
        children: [
          const SizedBox(height: UISpace.space1),
          SmartListTile(
            icon: Icons.alternate_email_rounded,
            title: l.dashboardAccountLogin,
            subtitle: user.login.isEmpty ? '—' : user.login,
          ),
          SmartListTile(
            divider: true,
            icon: Icons.badge_outlined,
            tone: SmartTone.success,
            title: l.dashboardAccountRole,
            status: SmartStatusChip(label: user.roleLabel, tone: SmartTone.success),
          ),
          if (user.phone.isNotEmpty)
            SmartListTile(
              divider: true,
              icon: Icons.phone_outlined,
              tone: SmartTone.info,
              title: l.dashboardAccountPhone,
              subtitle: user.phone,
            ),
          const SizedBox(height: UISpace.space1),
        ],
      ),
    );
  }
}
