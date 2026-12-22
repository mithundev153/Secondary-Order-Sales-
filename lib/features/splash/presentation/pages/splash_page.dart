import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:gbserp/core/routes/app_routes.dart';
import 'package:gbserp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:gbserp/features/auth/presentation/bloc/auth_event.dart';
import 'package:gbserp/features/auth/presentation/bloc/auth_state.dart';

/// The app has ONE splash: the phone's own launch screen (the GBSERP tile in the middle, the
/// "GBS ERP" wordmark at the foot, on brand blue — see `flutter_native_splash` in pubspec.yaml).
/// `main()` holds it up with `FlutterNativeSplash.preserve`; this first route sits under it, reads
/// the kept session, opens the dashboard (signed in) or sign-in, and only then lets it go. So the
/// user sees the splash and then the next screen — nothing in between.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  /// Same blue as the launch screen, in case a frame of this page ever shows.
  static const _brand = Color(0xFF004A9C);

  /// Never hold the splash longer than this, even if the session check hangs.
  static const _longest = Duration(seconds: 8);

  Timer? _failsafe;
  bool _released = false;

  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(const AuthCheckRequested());
    _failsafe = Timer(_longest, _release);
  }

  @override
  void dispose() {
    _failsafe?.cancel();
    _release();
    super.dispose();
  }

  void _release() {
    if (_released) return;
    _released = true;
    FlutterNativeSplash.remove();
  }

  void _go(String route) {
    Navigator.of(context).pushNamedAndRemoveUntil(route, (_) => false);
    // Let go once the next screen has drawn, so the splash hands straight over to it.
    WidgetsBinding.instance.addPostFrameCallback((_) => _release());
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
        if (route != null) _go(route);
      },
      child: const AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: _brand,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: Scaffold(backgroundColor: _brand),
      ),
    );
  }
}
