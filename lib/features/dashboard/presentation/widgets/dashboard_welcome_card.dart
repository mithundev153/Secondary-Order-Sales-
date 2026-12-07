import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// The card on the header gradient: a greeting by name.
class DashboardWelcomeCard extends StatelessWidget {
  final String name;

  const DashboardWelcomeCard({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final firstName = name.trim().split(' ').first;

    return SmartCard(
      icon: Icons.waving_hand_rounded,
      iconTone: SmartTone.warning,
      title: l.dashboardWelcome(firstName.isEmpty ? name : firstName),
      subtitle: l.dashboardWelcomeBody,
    );
  }
}
