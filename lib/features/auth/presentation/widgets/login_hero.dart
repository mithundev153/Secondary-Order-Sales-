import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/asset_images.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// The sign-in page's top row: the Secondary Sales tile and name, and a language switch.
class LoginTopBar extends StatelessWidget {
  final String appName;
  final String tagline;
  final String languageLabel;
  final VoidCallback onLanguageTap;

  const LoginTopBar({
    super.key,
    required this.appName,
    required this.tagline,
    required this.languageLabel,
    required this.onLanguageTap,
  });

  @override
  Widget build(BuildContext context) {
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TitleSmall(appName, maxLines: 1, overflow: TextOverflow.ellipsis),
              Caption(tagline, color: AppColors.fgMuted, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        const SizedBox(width: UISpace.space2),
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
                    LabelBold(languageLabel, color: AppColors.primary),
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

/// The greeting, open on the page — no card: the shop with its rising-sales badge floating on a soft
/// brand halo, and "Welcome back" with a line about the app under it.
class LoginWelcome extends StatelessWidget {
  final String title;
  final String subtitle;

  const LoginWelcome({super.key, required this.title, required this.subtitle});

  static const double _shopSize = 132;
  static const double _haloSize = 196;

  @override
  Widget build(BuildContext context) {
    return LoginFadeIn(
      child: Column(
        children: [
          SizedBox(
            width: _haloSize,
            height: _haloSize * 0.86,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // The halo: a soft blue glow with two faint rings, so the shop sits on light, not on a box.
                Container(
                  width: _haloSize,
                  height: _haloSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [AppColors.brand100.withValues(alpha: 0.75), AppColors.brand100.withValues(alpha: 0)],
                    ),
                  ),
                ),
                const _Ring(size: _haloSize * 0.78, alpha: 0.10, width: 2, color: AppColors.primary),
                const _Ring(size: _haloSize * 0.98, alpha: 0.06, width: 2, color: AppColors.primary),
                const _FloatingShop(size: _shopSize),
              ],
            ),
          ),
          const SizedBox(height: UISpace.space3),
          HeadlineMedium(title, align: TextAlign.center),
          const SizedBox(height: UISpace.space2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: UISpace.space4),
            child: BodySmall(subtitle, color: AppColors.fgMuted, align: TextAlign.center),
          ),
        ],
      ),
    );
  }
}

/// The shop illustration, bobbing gently up and down.
class _FloatingShop extends StatefulWidget {
  final double size;

  const _FloatingShop({required this.size});

  @override
  State<_FloatingShop> createState() => _FloatingShopState();
}

class _FloatingShopState extends State<_FloatingShop> with SingleTickerProviderStateMixin {
  late final AnimationController _bob = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(AssetImages.loginShop, width: widget.size, height: widget.size, fit: BoxFit.contain);
    // Still for those who turned animations off.
    if (MediaQuery.disableAnimationsOf(context)) return image;

    return AnimatedBuilder(
      animation: _bob,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, -6 * Curves.easeInOut.transform(_bob.value)),
        child: child,
      ),
      child: image,
    );
  }
}

class _Ring extends StatelessWidget {
  final double size;
  final double alpha;
  final double width;
  final Color color;

  const _Ring({required this.size, required this.alpha, this.width = 18, this.color = AppColors.fgInverse});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color.withValues(alpha: alpha), width: width),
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
