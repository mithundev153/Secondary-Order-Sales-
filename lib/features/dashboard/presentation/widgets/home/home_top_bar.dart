import 'package:flutter/material.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// The top of the home: a greeting for the time of day with the user's first name, an online /
/// offline chip, the notification bell, and (when [onAvatarTap] is given) their avatar.
class HomeTopBar extends StatelessWidget {
  final String name;
  final bool offline;
  /// Shows the avatar after the bell, opening this; null shows none.
  final VoidCallback? onAvatarTap;

  /// On the blue header: white name, light greeting, a frosted online chip.
  final bool onDark;

  /// Opens the side menu; shown as a frosted menu button before the greeting when given.
  final VoidCallback? onMenuTap;

  const HomeTopBar({
    super.key,
    required this.name,
    required this.offline,
    this.onAvatarTap,
    this.onDark = false,
    this.onMenuTap,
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

    final menu = onMenuTap;
    return Row(
      children: [
        if (menu != null) ...[
          Semantics(
            button: true,
            label: MaterialLocalizations.of(context).openAppDrawerTooltip,
            child: Material(
              color: Colors.white.withValues(alpha: onDark ? 0.14 : 1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: onDark ? Colors.white.withValues(alpha: 0.2) : AppColors.borderDefault),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: menu,
                child: SizedBox.square(
                  dimension: 42,
                  child: Icon(Icons.menu_rounded, color: onDark ? Colors.white : AppColors.fgDefault, size: 22),
                ),
              ),
            ),
          ),
          const SizedBox(width: UISpace.space3),
        ],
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
        if (onAvatarTap case final tap?) ...[
          const SizedBox(width: UISpace.space2),
          HomeAvatar(name: name, onTap: tap, semanticLabel: l.accountOpen),
        ],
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
