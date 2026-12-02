import 'package:flutter/material.dart';
import 'package:job_play/core/presentation/smart/smart.dart';
import 'package:job_play/core/theme/app_colors.dart';
import 'package:job_play/core/utils/asset_images.dart';
import 'package:job_play/core/utils/ui_spacing.dart';

/// The sign-in page's top row: the app tile and name, and a language switch.
class LoginTopBar extends StatelessWidget {
  final String appName;
  final String languageLabel;
  final VoidCallback onLanguageTap;

  const LoginTopBar({super.key, required this.appName, required this.languageLabel, required this.onLanguageTap});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Row(
      children: [
        Smart3DBox(
          radius: UIRadius.md,
          depth: SmartDepth.low,
          child: ClipRRect(
            borderRadius: UIRadius.md,
            child: Image.asset(AssetImages.logo, width: 44, height: 44),
          ),
        ),
        const SizedBox(width: UISpace.space3),
        Expanded(
          child: Text(
            appName,
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SmartPressable(
          onTap: onLanguageTap,
          child: Semantics(
            button: true,
            child: Smart3DBox(
              radius: UIRadius.pill,
              depth: SmartDepth.low,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space2),
                decoration: BoxDecoration(
                  color: AppColors.bgDefault,
                  borderRadius: UIRadius.pill,
                  border: Border.all(color: AppColors.borderDefault),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.translate_rounded, size: 16, color: AppColors.primary),
                    const SizedBox(width: UISpace.space1Half),
                    Text(
                      languageLabel,
                      style: text.labelLarge?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A raised brand card: the greeting, a line about the app, and what it is for as frosted pills.
class LoginHeroCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<(IconData, String)> features;

  const LoginHeroCard({super.key, required this.title, required this.subtitle, required this.features});

  static const _radius = BorderRadius.all(Radius.circular(28));

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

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
            const Positioned(right: -60, top: -70, child: _Ring(size: 210, alpha: 0.10)),
            const Positioned(left: -40, bottom: -80, child: _Ring(size: 160, alpha: 0.07)),
            Padding(
              padding: const EdgeInsets.all(UISpace.space5),
              child: LoginFadeIn(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: text.headlineMedium?.copyWith(
                        color: AppColors.fgInverse,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: UISpace.space2),
                    Text(
                      subtitle,
                      style: text.bodyMedium?.copyWith(color: AppColors.fgInverse.withValues(alpha: 0.82), height: 1.45),
                    ),
                    const SizedBox(height: UISpace.space4),
                    Wrap(
                      spacing: UISpace.space2,
                      runSpacing: UISpace.space2,
                      children: [for (final (icon, label) in features) _FrostedPill(icon: icon, label: label)],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FrostedPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FrostedPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space1Half),
      decoration: BoxDecoration(
        color: AppColors.fgInverse.withValues(alpha: 0.14),
        borderRadius: UIRadius.pill,
        border: Border.all(color: AppColors.fgInverse.withValues(alpha: 0.22)),
      ),
      foregroundDecoration: Smart3D.sheen(UIRadius.pill, alpha: 0.2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.fgInverse),
          const SizedBox(width: UISpace.space1Half),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.fgInverse,
              fontWeight: FontWeight.w700,
            ),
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

/// Fades and slides its child up into place once, after [delay].
class LoginFadeIn extends StatelessWidget {
  final Widget child;
  final Duration delay;

  const LoginFadeIn({super.key, required this.child, this.delay = Duration.zero});

  @override
  Widget build(BuildContext context) {
    final total = SmartMotion.slow + delay + const Duration(milliseconds: 200);
    final start = delay.inMilliseconds / total.inMilliseconds;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, 1, curve: Curves.easeOutCubic),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 16 * (1 - t)), child: child),
      ),
      child: child,
    );
  }
}
