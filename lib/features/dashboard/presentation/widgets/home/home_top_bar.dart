import 'package:flutter/material.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// The top of the home: a greeting for the time of day with the user's first name, an online /
/// offline chip, the notification bell, and their avatar, which opens the account sheet.
class HomeTopBar extends StatelessWidget {
  final String name;
  final bool offline;
  final VoidCallback onAvatarTap;

  /// On the blue header: white name, light greeting, a frosted online chip.
  final bool onDark;

  const HomeTopBar({
    super.key,
    required this.name,
    required this.offline,
    required this.onAvatarTap,
    this.onDark = false,
  });

  String _greeting(AppLocalizations l) {
    final hour = DateTime.now().hour;
    if (hour < 12) return l.greetingMorning;
    if (hour < 17) return l.greetingAfternoon;
    return l.greetingEvening;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final firstName = name.trim().split(' ').first;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_greeting(l), style: text.labelLarge?.copyWith(color: onDark ? AppColors.brand100 : AppColors.fgMuted)),
              const SizedBox(height: UISpace.space0),
              Text(
                firstName.isEmpty ? name : firstName,
                style: text.headlineSmall?.copyWith(
                  color: onDark ? Colors.white : AppColors.fgDefault,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (onDark)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: UISpace.space2Half, vertical: UISpace.space1Half),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: UIRadius.pill,
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: offline ? AppColors.warning : const Color(0xFF4ADE80),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: UISpace.space1Half),
                Text(
                  offline ? l.statusOffline : l.statusOnline,
                  style: text.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          )
        else
          SmartStatusChip(
            label: offline ? l.statusOffline : l.statusOnline,
            tone: offline ? SmartTone.danger : SmartTone.success,
          ),
        const SizedBox(width: UISpace.space2),
        const NotificationBell(),
        const SizedBox(width: UISpace.space2),
        HomeAvatar(name: name, onTap: onAvatarTap, semanticLabel: l.accountOpen),
      ],
    );
  }
}

/// The user's initials on a brand gradient circle with a white ring — 3D like the rest.
class HomeAvatar extends StatelessWidget {
  final String name;
  final double size;
  final VoidCallback? onTap;
  final String? semanticLabel;

  const HomeAvatar({super.key, required this.name, this.size = 48, this.onTap, this.semanticLabel});

  static String initialsOf(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.brand400, AppColors.brand700],
        ),
        border: Border.all(color: AppColors.bgDefault, width: 3),
        boxShadow: Smart3D.shadow(SmartDepth.mid, tint: AppColors.primary),
      ),
      foregroundDecoration: Smart3D.sheen(BorderRadius.circular(size / 2), alpha: 0.4),
      child: Text(
        initialsOf(name),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: AppColors.fgInverse,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.36,
        ),
      ),
    );

    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      child: SmartPressable(onTap: onTap, child: avatar),
    );
  }
}
