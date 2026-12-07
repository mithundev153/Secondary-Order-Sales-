import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/core/presentation/smart/smart_depth.dart';

/// A single icon + label + subtitle row with a chevron, used inside a
/// "Quick Actions"-style card. Originally lived as a private widget in
/// the distributor home tab; pulled out here so any dashboard (ZM,
/// distributor, etc.) can use the exact same tile instead of each
/// re-implementing its own copy.
class ColorfulActionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const ColorfulActionTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Smart3DBox(
      radius: UIRadius.md,
      depth: SmartDepth.low,
      sheen: false,
      pressable: true,
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: UISpace.paddingM,
              vertical: UISpace.space3,
            ),
            child: Row(
              children: [
                Container(
                  width: UISpace.space10,
                  height: UISpace.space10,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    borderRadius: UIRadius.md,
                  ),
                  child: Icon(icon, color: iconColor, size: UISpace.iconS),
                ),
  
                const SizedBox(width: UISpace.space3),
  
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Label(label),
                      const SizedBox(height: 2),
                      Caption(subtitle, color: AppColors.fgMuted, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
  
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.fgFaint,
                  size: UISpace.iconS,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
