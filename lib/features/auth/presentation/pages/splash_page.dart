import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:job_play/core/routes/app_routes.dart';
import 'package:job_play/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:job_play/features/auth/presentation/bloc/auth_event.dart';
import 'package:job_play/features/auth/presentation/bloc/auth_state.dart';

/// Continues the native splash pixel for pixel — the same brand blue and the same logo tile at the
/// same size — so the phone shows ONE splash, not the system icon followed by a second screen.
/// Meanwhile the kept session is read, then the dashboard (signed in) or login opens.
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
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        final route = switch (state) {
          Authenticated(:final user) => user.userRole.homeRoute,
          Unauthenticated() => AppRoutes.signIn,
          _ => null,
        };
        if (route != null) Navigator.of(context).pushNamedAndRemoveUntil(route, (_) => false);
      },
      child: const AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: _brand,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: _brand,
          body: Center(
            child: Image(
              image: AssetImage('assets/images/splash_android12.png'),
              width: _iconBox,
              height: _iconBox,
              gaplessPlayback: true,
            ),
          ),
        ),
      ),
    );
  }
}
