import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A row of a profile screen's action list: an icon on a grey square, a label and a chevron.
class ProfileActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? labelColor;
  final Color? iconColor;

  const ProfileActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.labelColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: _buildTile(),
    );
  }

  Widget _buildTile() {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: UISpace.space8,
        height: UISpace.space8,
        decoration: BoxDecoration(
          color: AppColors.bgMuted,
          borderRadius: UIRadius.sm,
        ),
        child: Icon(icon, color: iconColor ?? AppColors.fgMuted, size: UISpace.iconS),
      ),
      title: Label(label, color: labelColor),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.fgMuted),
    );
  }
}
