import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:job_play/core/presentation/smart/dashboard/dashboard_header_gradient.dart';
import 'package:job_play/core/presentation/smart/image_widgets/app_logo_lockup.dart';
import 'package:job_play/core/routes/app_routes.dart';
import 'package:job_play/core/utils/ui_spacing.dart';
import 'package:job_play/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:job_play/features/auth/presentation/bloc/auth_event.dart';
import 'package:job_play/features/auth/presentation/bloc/auth_state.dart';

/// The logo on the brand gradient while the kept session is read, then the dashboard (signed in) or login.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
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
      // The lockup is light, so it sits on the brand gradient.
      child: const Scaffold(
        body: Stack(
          children: [
            Positioned.fill(child: DashboardHeaderGradient()),
            Center(child: AppLogoLockup(width: UISpace.space24 * 2)),
          ],
        ),
      ),
    );
  }
}
