import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart_depth.dart';
import 'package:secondary_sales/core/presentation/smart/smart_pressable.dart';
import 'package:secondary_sales/core/presentation/smart/smart_tone.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A white card with a soft shadow and an optional header (title, subtitle, trailing action).
/// Give it [onTap] and the whole card presses; give it [accent] and a thin coloured bar runs
/// down its left edge (e.g. a status).
///
/// ```dart
/// SmartCard(
///   title: 'Today',
///   action: 'See all',
///   onAction: () => ...,
///   child: ...,
/// )
/// ```
class SmartCard extends StatelessWidget {
  final Widget? child;
  final String? title;
  final String? subtitle;
  final IconData? icon;
  final SmartTone iconTone;

  /// A text button in the header's corner, e.g. "See all".
  final String? action;
  final VoidCallback? onAction;
  final VoidCallback? onTap;
  final SmartTone? accent;
  final EdgeInsetsGeometry padding;

  /// The space between the header and [child].
  final double gap;

  /// How far the card stands off the page; tapping a card presses it in.
  final SmartDepth depth;

  const SmartCard({
    super.key,
    this.child,
    this.title,
    this.subtitle,
    this.icon,
    this.iconTone = SmartTone.brand,
    this.action,
    this.onAction,
    this.onTap,
    this.accent,
    this.padding = const EdgeInsets.all(UISpace.paddingM),
    this.gap = UISpace.space3,
    this.depth = SmartDepth.mid,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final hasHeader = title != null || subtitle != null || action != null;

    final header = Row(
      children: [
        if (icon != null) ...[
          SmartIconBadge(icon: icon!, tone: iconTone),
          const SizedBox(width: UISpace.space3),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null)
                Text(
                  title!,
                  style: text.titleMedium?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: text.labelMedium?.copyWith(color: AppColors.fgMuted, fontWeight: FontWeight.w500),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              visualDensity: VisualDensity.compact,
              textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            child: Text(action!),
          ),
      ],
    );

    final body = Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasHeader) header,
          if (hasHeader && child != null) SizedBox(height: gap),
          ?child,
        ],
      ),
    );

    Widget card(bool pressed) => AnimatedContainer(
      duration: SmartMotion.fast,
      curve: SmartMotion.curve,
      clipBehavior: Clip.antiAlias,
      transform: Matrix4.translationValues(0, pressed ? 2 : 0, 0),
      decoration: BoxDecoration(
        gradient: Smart3D.surface(AppColors.bgDefault),
        borderRadius: UIRadius.xl,
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: Smart3D.shadow(depth, pressed: pressed),
      ),
      child: accent == null
          ? body
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 4,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Smart3D.lighten(accent!.strong, 0.08), Smart3D.darken(accent!.strong, 0.08)],
                      ),
                    ),
                  ),
                  Expanded(child: body),
                ],
              ),
            ),
    );

    return SmartPressable(onTap: onTap, builder: (context, pressed) => card(pressed));
  }
}

/// A list row: an icon on a tinted square, a title and a subtitle, and on the right a [value], a
/// [status] chip, or a chevron when it can be tapped. Put several in a [SmartCard] with
/// `padding: EdgeInsets.zero`, and [divider] draws the line between them.
class SmartListTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final SmartTone tone;

  /// A figure or short text on the right, e.g. "৳ 12,500".
  final String? value;
  final SmartStatusChip? status;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// A hairline above the row, for every row but the first in a group.
  final bool divider;

  const SmartListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.tone = SmartTone.brand,
    this.value,
    this.status,
    this.trailing,
    this.onTap,
    this.divider = false,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    final right = trailing ??
        (status ??
            (value != null
                ? Text(
                    value!,
                    style: text.titleMedium?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w700),
                  )
                : onTap != null
                ? const Icon(Icons.chevron_right_rounded, color: AppColors.fgFaint)
                : null));

    final row = Container(
      padding: const EdgeInsets.symmetric(horizontal: UISpace.paddingM, vertical: UISpace.space3),
      decoration: BoxDecoration(
        border: divider ? const Border(top: BorderSide(color: AppColors.borderDefault)) : null,
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            SmartIconBadge(icon: icon!, tone: tone),
            const SizedBox(width: UISpace.space3),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: text.bodyLarge?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(
                    subtitle!,
                    style: text.labelMedium?.copyWith(color: AppColors.fgMuted, fontWeight: FontWeight.w500),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          if (right != null) ...[const SizedBox(width: UISpace.space2), right],
        ],
      ),
    );

    if (onTap == null) return row;
    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, child: row),
    );
  }
}

/// An icon on a rounded, tinted square.
class SmartIconBadge extends StatelessWidget {
  final IconData icon;
  final SmartTone tone;
  final double size;

  const SmartIconBadge({super.key, required this.icon, this.tone = SmartTone.brand, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: Smart3D.surface(tone.soft, strength: 1.8),
        borderRadius: UIRadius.md,
        border: Border.all(color: Smart3D.darken(tone.soft, 0.04)),
        boxShadow: Smart3D.glow(tone.strong, alpha: 0.16, blur: 10),
      ),
      foregroundDecoration: Smart3D.sheen(UIRadius.md, alpha: 0.7),
      child: Icon(icon, size: size * 0.5, color: tone.ink),
    );
  }
}

/// A small pill with a dot: a status such as "Approved" or "Pending".
class SmartStatusChip extends StatelessWidget {
  final String label;
  final SmartTone tone;

  const SmartStatusChip({super.key, required this.label, this.tone = SmartTone.neutral});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space2Half, vertical: UISpace.space1),
      decoration: BoxDecoration(
        gradient: Smart3D.surface(tone.soft, strength: 1.6),
        borderRadius: UIRadius.pill,
        border: Border.all(color: Smart3D.darken(tone.soft, 0.05)),
        boxShadow: Smart3D.shadow(SmartDepth.low, tint: tone.strong),
      ),
      foregroundDecoration: Smart3D.sheen(UIRadius.pill, alpha: 0.6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: tone.strong,
              shape: BoxShape.circle,
              boxShadow: Smart3D.glow(tone.strong, alpha: 0.5, blur: 4),
            ),
          ),
          const SizedBox(width: UISpace.space1Half),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: tone.ink, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
