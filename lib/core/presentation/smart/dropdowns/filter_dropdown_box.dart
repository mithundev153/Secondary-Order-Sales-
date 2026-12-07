import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A dropdown-styled filter trigger: an icon, what is picked (or the filter's name), a clear "×"
/// once something is, and a caret. Filter sheets use it for the choices that open a picker of their
/// own — a date range, a delivery person. Tapping it calls [onTap]; this widget only renders the box.
class FilterDropdownBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const FilterDropdownBox({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: UIRadius.md,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space3),
        decoration: BoxDecoration(
          color: AppColors.bgDefault,
          borderRadius: UIRadius.md,
          border: Border.all(color: isActive ? AppColors.primary.withValues(alpha: 0.4) : AppColors.borderDefault),
        ),
        child: Row(
          children: [
            Icon(icon, size: UISpace.iconXs, color: isActive ? AppColors.primary : AppColors.fgMuted),
            const SizedBox(width: UISpace.space2),
            Expanded(
              child: Eyebrow(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                color: isActive ? AppColors.fgDefault : AppColors.fgMuted,
              ),
            ),
            if (isActive && onClear != null) ...[
              InkWell(
                onTap: onClear,
                child: const Icon(Icons.close_rounded, size: UISpace.iconXs, color: AppColors.fgMuted),
              ),
              const SizedBox(width: UISpace.space1),
            ],
            const Icon(Icons.keyboard_arrow_down_rounded, size: UISpace.iconXs, color: AppColors.fgMuted),
          ],
        ),
      ),
    );
  }
}
