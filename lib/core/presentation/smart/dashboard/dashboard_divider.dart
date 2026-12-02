import 'package:flutter/material.dart';
import 'package:job_play/core/theme/app_colors.dart';
import 'package:job_play/core/utils/ui_spacing.dart';

/// The hairline rule between a card's blocks.
class DashboardDivider extends StatelessWidget {
  const DashboardDivider({super.key});

  @override
  Widget build(BuildContext context) =>
      const Divider(height: UISpace.hairline, thickness: UISpace.hairline, color: AppColors.borderDefault);
}
