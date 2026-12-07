import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart_depth.dart';
import 'package:secondary_sales/core/presentation/smart/smart_pressable.dart';
import 'package:secondary_sales/core/presentation/smart/smart_tone.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// The one-line story of the phone's data, in the order that matters most:
///
/// 1. **Offline** (amber) — "You're offline · 3 changes saved on this phone".
/// 2. **Couldn't sync** (red) — "2 changes couldn't sync · Tap to review".
/// 3. **Syncing** (blue, spinner) — "Syncing 3 changes…".
///
/// Nothing to say — it folds away. It only shows what it is given; `OfflineStatusBanner` feeds it
/// from the app's connectivity and sync state.
class SmartSyncBanner extends StatelessWidget {
  final bool offline;
  final int pending;
  final int failed;
  final bool syncing;
  final VoidCallback? onTap;

  const SmartSyncBanner({
    super.key,
    required this.offline,
    this.pending = 0,
    this.failed = 0,
    this.syncing = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    final (SmartTone, IconData, String, String)? content = switch (this) {
      _ when offline => (
        SmartTone.warning,
        Icons.cloud_off_rounded,
        l.offlineBannerTitle,
        pending > 0 ? l.offlineBannerPending(pending) : l.offlineBannerBody,
      ),
      _ when failed > 0 => (SmartTone.danger, Icons.sync_problem_rounded, l.syncBannerFailed(failed), l.syncBannerFailedBody),
      _ when pending > 0 || syncing => (
        SmartTone.info,
        Icons.cloud_upload_rounded,
        l.syncBannerSyncing(pending),
        l.syncBannerSyncingBody,
      ),
      _ => null,
    };

    return AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: content == null
            ? const SizedBox(width: double.infinity, key: ValueKey('none'))
            : _Banner(
                key: ValueKey(content.$3),
                tone: content.$1,
                icon: content.$2,
                title: content.$3,
                body: content.$4,
                busy: syncing && !offline,
                onTap: onTap,
              ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  final SmartTone tone;
  final IconData icon;
  final String title;
  final String body;
  final bool busy;
  final VoidCallback? onTap;

  const _Banner({
    super.key,
    required this.tone,
    required this.icon,
    required this.title,
    required this.body,
    required this.busy,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    final banner = Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(UISpace.space3, UISpace.space3, UISpace.space3, UISpace.space3),
      decoration: BoxDecoration(
        gradient: Smart3D.surface(tone.soft, strength: 1.4),
        borderRadius: UIRadius.lg,
        border: Border.all(color: Smart3D.darken(tone.soft, 0.06)),
        boxShadow: Smart3D.shadow(SmartDepth.low, tint: tone.strong),
      ),
      foregroundDecoration: Smart3D.sheen(UIRadius.lg, alpha: 0.5),
      child: Row(
        children: [
          Container(
            width: UISpace.space10,
            height: UISpace.space10,
            decoration: BoxDecoration(
              gradient: Smart3D.surface(tone.strong),
              shape: BoxShape.circle,
              boxShadow: Smart3D.glow(tone.strong, alpha: 0.3, blur: 10),
            ),
            child: busy
                ? const Padding(
                    padding: EdgeInsets.all(UISpace.space2Half),
                    child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                  )
                : Icon(icon, size: 20, color: Colors.white),
          ),
          const SizedBox(width: UISpace.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall?.copyWith(color: tone.ink, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: UISpace.space0),
                Text(
                  body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(color: AppColors.fgMuted, height: 1.35),
                ),
              ],
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: UISpace.space2),
            Icon(Icons.chevron_right_rounded, color: tone.ink),
          ],
        ],
      ),
    );

    return Semantics(
      liveRegion: true,
      button: onTap != null,
      child: onTap == null ? banner : SmartPressable(onTap: onTap, child: banner),
    );
  }
}
