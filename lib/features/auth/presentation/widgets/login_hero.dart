import 'package:flutter/material.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/asset_images.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';

/// The sign-in page's brand header: the gradient across the top with the language switch in its
/// corner, and in the middle the app's tile, its name and the user's role in small capitals.
/// The sign-in card sits over its lower edge.
class LoginHeader extends StatelessWidget {
  final String appName;
  final String roleTag;
  final String languageLabel;
  final VoidCallback onLanguageTap;

  /// How far the card below rides up over the header.
  final double overlap;

  const LoginHeader({
    super.key,
    required this.appName,
    required this.roleTag,
    required this.languageLabel,
    required this.onLanguageTap,
    required this.overlap,
  });

  static const double _logoSize = 72;
  static const _radius = BorderRadius.vertical(bottom: Radius.circular(32));

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;

    return ClipRRect(
      borderRadius: _radius,
      child: Stack(
        children: [
          const Positioned.fill(child: DashboardHeaderGradient(watermark: BrandWatermark.header())),
          Padding(
            padding: EdgeInsets.fromLTRB(UISpace.paddingM, top + UISpace.space2, UISpace.paddingM, overlap + UISpace.space5),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: _LanguagePill(label: languageLabel, onTap: onLanguageTap),
                ),
                const SizedBox(height: UISpace.space2),
                LoginFadeIn(
                  child: Column(
                    children: [
                      Smart3DBox(
                        radius: UIRadius.xl,
                        depth: SmartDepth.mid,
                        lipColor: AppColors.brand800,
                        shadowTint: AppColors.brand900,
                        child: ClipRRect(
                          borderRadius: UIRadius.xl,
                          child: Image.asset(AssetImages.logo, width: _logoSize, height: _logoSize),
                        ),
                      ),
                      const SizedBox(height: UISpace.space3),
                      HeadlineMedium(appName, color: AppColors.fgInverse, align: TextAlign.center),
                      const SizedBox(height: UISpace.space1),
                      Eyebrow(roleTag.toUpperCase(), color: AppColors.brand100, align: TextAlign.center),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The language switch on the header: a frosted pill.
class _LanguagePill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _LanguagePill({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: SmartPressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space1Half),
          decoration: BoxDecoration(
            color: AppColors.fgInverse.withValues(alpha: 0.14),
            borderRadius: UIRadius.pill,
            border: Border.all(color: AppColors.fgInverse.withValues(alpha: 0.24)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.translate_rounded, size: 15, color: AppColors.fgInverse),
              const SizedBox(width: UISpace.space1Half),
              CaptionBold(label, color: AppColors.fgInverse),
            ],
          ),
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
