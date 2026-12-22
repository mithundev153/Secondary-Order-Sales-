import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/common/auth/user_scope.dart';
import 'package:gbserp/core/di/service_locator.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:gbserp/features/auth/presentation/bloc/auth_state.dart';
import 'package:gbserp/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:gbserp/features/zonal_manager/presentation/pages/zm_dashboard_page.dart';

/// What opens after sign-in: the app of the signed-in user's role. A salesperson gets the
/// salesperson app ([DashboardPage]); a zonal or divisional manager the manager app
/// ([ZmDashboardPage]). The role last seen for this user is remembered on the phone, so the right
/// app opens at once; when the profile from Odoo says otherwise, the app switches.
class RoleHomePage extends StatefulWidget {
  const RoleHomePage({super.key});

  @override
  State<RoleHomePage> createState() => _RoleHomePageState();
}

class _RoleHomePageState extends State<RoleHomePage> {
  final _scope = sl<UserScope>();
  int? _uid;
  Future<WorkScope>? _restored;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! Authenticated) {
      return const Scaffold(backgroundColor: AppColors.bg, body: Center(child: CircularProgressIndicator()));
    }
    final uid = auth.user.id;
    if (uid != _uid) {
      _uid = uid;
      _restored = _scope.of(uid);
    }

    return FutureBuilder<WorkScope>(
      future: _restored,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Scaffold(backgroundColor: AppColors.bg, body: Center(child: CircularProgressIndicator()));
        }
        return ValueListenableBuilder<WorkScope>(
          valueListenable: _scope,
          builder: (context, scope, _) => scope.isArea ? const ZmDashboardPage() : const DashboardPage(),
        );
      },
    );
  }
}
