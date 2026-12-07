import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/core/presentation/smart/smart_depth.dart';

/// ======================================================
/// APP FILTER CHIP
/// ------------------------------------------------------
/// One thing a list is narrowed by, shown above the list: an icon and what was picked, as a pill.
///
/// - [onRemove]: a ✕ that takes this filter off (tapping the chip does the same).
/// - [onTap] alone: a ▾, for something that cannot be taken off but can be changed — the dealer
///   a list is for — usually opening the filters.
/// - [emphasised]: filled brand, for that always-on choice; the rest are soft brand.
///
/// Usage:
/// ```dart
/// AppFilterChipBar(
///   chips: [
///     AppFilterChip(icon: Icons.storefront_outlined, label: dealer.name, onTap: openFilters, emphasised: true),
///     AppFilterChip(icon: Icons.location_on_outlined, label: market.name, onRemove: clearMarket),
///   ],
///   clearLabel: l.clearFilters,
///   onClearAll: clearAll,
/// )
/// ```
/// ======================================================
class AppFilterChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onRemove;
  final VoidCallback? onTap;
  final bool emphasised;

  const AppFilterChip({
    super.key,
    required this.icon,
    required this.label,
    this.onRemove,
    this.onTap,
    this.emphasised = false,
  });

  /// A long label stops here and ellipsizes, so one chip cannot take the whole row.
  static const double maxLabelWidth = 180;

  @override
  Widget build(BuildContext context) {
    final ink = emphasised ? AppColors.fgInverse : AppColors.brand700;
    final remove = onRemove;

    return Smart3DBox(
      radius: UIRadius.pill,
      depth: SmartDepth.low,
      pressable: onTap != null,
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: emphasised ? AppColors.primary : AppColors.brand50,
          borderRadius: UIRadius.pill,
          child: InkWell(
            onTap: onTap ?? remove,
            borderRadius: UIRadius.pill,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                UISpace.space3,
                UISpace.space1Half,
                remove != null ? UISpace.space2 : UISpace.space3,
                UISpace.space1Half,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: UISpace.iconXs, color: ink),
                  const SizedBox(width: UISpace.space1Half),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: maxLabelWidth),
                    child: CaptionBold(label, color: ink, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  if (remove != null) ...[
                    const SizedBox(width: UISpace.space1),
                    Icon(Icons.close_rounded, size: UISpace.iconXs, color: ink),
                  ] else if (onTap != null) ...[
                    const SizedBox(width: UISpace.space1),
                    Icon(Icons.expand_more_rounded, size: UISpace.iconXs, color: ink),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A row of [AppFilterChip]s that scrolls sideways, with a "Clear" text button at its end when
/// [onClearAll] is given. Shows nothing when there are no chips.
class AppFilterChipBar extends StatelessWidget {
  final List<AppFilterChip> chips;
  final String? clearLabel;
  final VoidCallback? onClearAll;
  final EdgeInsetsGeometry padding;

  const AppFilterChipBar({
    super.key,
    required this.chips,
    this.clearLabel,
    this.onClearAll,
    this.padding = const EdgeInsets.symmetric(horizontal: UISpace.paddingM),
  });

  static const double height = UISpace.space8 + UISpace.space1;

  @override
  Widget build(BuildContext context) {
    if (chips.isEmpty) return const SizedBox.shrink();
    final clear = onClearAll;

    return SizedBox(
      height: height,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: padding,
        children: [
          for (final chip in chips)
            Padding(padding: const EdgeInsets.only(right: UISpace.space2), child: Center(child: chip)),
          if (clear != null && clearLabel != null)
            Center(
              child: TextButton.icon(
                onPressed: clear,
                icon: const Icon(Icons.close_rounded, size: UISpace.iconXs),
                label: CaptionBold(clearLabel!, color: AppColors.primary),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: UISpace.space2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
