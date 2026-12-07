import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// A placeholder where the first feature's card will go.
class DashboardStartCard extends StatelessWidget {
  const DashboardStartCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return SmartCard(
      accent: SmartTone.brand,
      icon: Icons.rocket_launch_outlined,
      title: l.dashboardStartTitle,
      subtitle: l.dashboardStartBody,
    );
  }
}
