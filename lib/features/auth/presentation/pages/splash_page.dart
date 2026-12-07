import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/routes/app_routes.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_event.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_state.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// Continues the native splash pixel for pixel — the same brand blue and the same Secondary Sales
/// tile at the same size, in the same place — so the phone shows ONE splash. Under the tile the
/// app's name and what it is for fade in, with a small spinner at the foot, while the kept session
/// is read; then the dashboard (signed in) or sign-in opens.
///
/// Keep [_brand] and the image in step with `flutter_native_splash` in pubspec.yaml.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  static const _brand = Color(0xFF004A9C);

  /// Android 12+ draws the splash icon in a 240 dp box; the png is made for exactly that box.
  static const _iconBox = 240.0;

  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(const AuthCheckRequested());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        final route = switch (state) {
          Authenticated(:final user) => user.userRole.homeRoute,
          Unauthenticated() => AppRoutes.signIn,
          _ => null,
        };
        if (route != null) Navigator.of(context).pushNamedAndRemoveUntil(route, (_) => false);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: _brand,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: _brand,
          body: Stack(
            children: [
              // Exactly where the native splash put it.
              const Center(
                child: Image(
                  image: AssetImage('assets/images/splash_android12.png'),
                  width: _iconBox,
                  height: _iconBox,
                  gaplessPlayback: true,
                ),
              ),
              Align(
                alignment: const Alignment(0, 0.42),
                child: _FadeUp(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      HeadlineMedium(l.appName, color: AppColors.fgInverse, align: TextAlign.center),
                      const SizedBox(height: UISpace.space1),
                      Caption(l.splashTagline, color: AppColors.brand100, align: TextAlign.center),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: MediaQuery.paddingOf(context).bottom + UISpace.space10,
                child: const _FadeUp(
                  delay: Duration(milliseconds: 250),
                  child: Center(
                    child: SizedBox(
                      width: UISpace.space6,
                      height: UISpace.space6,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.fgInverse),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fades and lifts its child into place once, after [delay].
class _FadeUp extends StatelessWidget {
  final Widget child;
  final Duration delay;

  const _FadeUp({required this.child, this.delay = Duration.zero});

  @override
  Widget build(BuildContext context) {
    final total = const Duration(milliseconds: 500) + delay;
    final start = delay.inMilliseconds / total.inMilliseconds;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, 1, curve: Curves.easeOutCubic),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 12 * (1 - t)), child: child),
      ),
      child: child,
    );
  }
}
