import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/presentation/smart/smart_depth.dart';

class StatCardWidget extends StatelessWidget {
  final Widget icon;
  final Color iconColor;
  final Widget titleWidget;
  final Widget? subtitleWidget;
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  const StatCardWidget({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.titleWidget,
    this.subtitleWidget,
    required this.label,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Smart3DBox(
      radius: BorderRadius.circular(8),
      depth: SmartDepth.low,
      sheen: false,
      pressable: onTap != null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        color: isSelected ? iconColor.withValues(alpha: 0.05) : AppColors.bgDefault,
        child: Material(
          color: AppColors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(child: icon),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        titleWidget,
                        if (subtitleWidget != null) ...[
                          const SizedBox(height: 2),
                          subtitleWidget!,
                        ],
                        const SizedBox(height: 2),
                        Caption(
                          label,
                          color: AppColors.fgMuted,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
