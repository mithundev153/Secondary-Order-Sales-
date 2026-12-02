import 'package:flutter/material.dart';
import 'package:job_play/core/presentation/smart/smart.dart';
import 'package:job_play/core/theme/app_colors.dart';
import 'package:job_play/core/utils/ui_spacing.dart';
import 'package:job_play/features/auth/domain/entities/auth_user.dart';
import 'package:job_play/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// The home's centrepiece: a raised brand card with the role and today's date on top, and three
/// frosted figures underneath — what the account may do, the connection, and the app version.
class HomeHeroCard extends StatelessWidget {
  final AuthUser user;
  final bool offline;
  final String version;

  const HomeHeroCard({super.key, required this.user, required this.offline, required this.version});

  static const _radius = BorderRadius.all(Radius.circular(28));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final today = DateFormat.MMMMEEEEd(l.localeName).format(DateTime.now());

    return Smart3DBox(
      radius: _radius,
      depth: SmartDepth.high,
      lipColor: AppColors.brand800,
      shadowTint: AppColors.primary,
      child: ClipRRect(
        borderRadius: _radius,
        child: Stack(
          children: [
            const Positioned.fill(child: DashboardHeaderGradient()),
            // Soft rings of light for depth.
            Positioned(right: -50, top: -60, child: _Ring(size: 200, alpha: 0.10)),
            Positioned(right: 30, bottom: -70, child: _Ring(size: 140, alpha: 0.07)),
            Padding(
              padding: const EdgeInsets.all(UISpace.space5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Role on the left, date on the right; on a narrow phone the date drops under it.
                  SizedBox(
                    // Full width, so spaceBetween can push the date to the right edge.
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: UISpace.space2,
                      runSpacing: UISpace.space2,
                      children: [
                        _Frosted(
                          padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space1Half),
                          radius: UIRadius.pill,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.badge_outlined, size: 16, color: AppColors.fgInverse),
                              const SizedBox(width: UISpace.space1Half),
                              Flexible(
                                child: Text(
                                  user.roleLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.labelLarge?.copyWith(
                                    color: AppColors.fgInverse,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.fgInverse),
                            const SizedBox(width: UISpace.space1),
                            Text(
                              today,
                              maxLines: 1,
                              style: text.labelMedium?.copyWith(color: AppColors.fgInverse.withValues(alpha: 0.85)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: UISpace.space5),
                  Text(
                    l.homeHeroTitle,
                    style: text.headlineSmall?.copyWith(
                      color: AppColors.fgInverse,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: UISpace.space1),
                  Text(
                    l.homeHeroBody,
                    style: text.bodyMedium?.copyWith(color: AppColors.fgInverse.withValues(alpha: 0.82)),
                  ),
                  const SizedBox(height: UISpace.space5),
                  Row(
                    children: [
                      Expanded(
                        child: _Figure(
                          icon: Icons.verified_user_outlined,
                          value: '${user.permissions.length}',
                          label: l.homeFigureAccess,
                        ),
                      ),
                      const SizedBox(width: UISpace.space2),
                      Expanded(
                        child: _Figure(
                          icon: offline ? Icons.cloud_off_rounded : Icons.cloud_done_outlined,
                          value: offline ? l.statusOffline : l.statusOnline,
                          label: l.homeFigureConnection,
                        ),
                      ),
                      const SizedBox(width: UISpace.space2),
                      Expanded(
                        child: _Figure(
                          icon: Icons.system_update_alt_rounded,
                          value: version.isEmpty ? '—' : version,
                          label: l.homeFigureVersion,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A frosted-glass tile on the gradient.
class _Frosted extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius radius;

  const _Frosted({required this.child, required this.padding, required this.radius});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.fgInverse.withValues(alpha: 0.14),
        borderRadius: radius,
        border: Border.all(color: AppColors.fgInverse.withValues(alpha: 0.22)),
      ),
      foregroundDecoration: Smart3D.sheen(radius, alpha: 0.2),
      child: child,
    );
  }
}

class _Figure extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _Figure({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return _Frosted(
      padding: const EdgeInsets.all(UISpace.space3),
      radius: UIRadius.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.fgInverse),
          const SizedBox(height: UISpace.space2),
          Text(
            value,
            style: text.titleMedium?.copyWith(color: AppColors.fgInverse, fontWeight: FontWeight.w800),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            label,
            style: text.labelSmall?.copyWith(color: AppColors.fgInverse.withValues(alpha: 0.78)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  final double size;
  final double alpha;

  const _Ring({required this.size, required this.alpha});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.fgInverse.withValues(alpha: alpha), width: 18),
        ),
      ),
    );
  }
}
