import 'package:flutter/material.dart';
import 'package:job_play/core/offline/presentation/pages/sync_center_page.dart';
import 'package:job_play/core/routes/app_routes.dart';
import 'package:job_play/features/auth/presentation/pages/login_page.dart';
import 'package:job_play/features/auth/presentation/pages/splash_page.dart';
import 'package:job_play/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:job_play/features/dashboard/presentation/pages/ui_kit_page.dart';
import 'package:job_play/features/leave/presentation/pages/apply_leave_page.dart';
import 'package:job_play/features/leave/presentation/pages/leave_requests_page.dart';
// @generator:imports

/// Builds the page for each [AppRoutes] name. Every route carries its name in its settings, which
/// `SessionExpiryHandler` relies on to tell whether sign-in is already showing.
class AppPages {
  AppPages._();

  static Route<dynamic> generateRoute(RouteSettings settings) {
    final page = switch (settings.name) {
      AppRoutes.splash => const SplashPage(),
      AppRoutes.signIn => const LoginPage(),
      AppRoutes.dashboard => const DashboardPage(),
      AppRoutes.uiKit => const UiKitPage(),
      AppRoutes.syncCenter => const SyncCenterPage(),
      AppRoutes.leaveApply => const ApplyLeavePage(),
      AppRoutes.leaveRequests => const LeaveRequestsPage(),
      // @generator:pages
      _ => const SplashPage(),
    };

    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}
