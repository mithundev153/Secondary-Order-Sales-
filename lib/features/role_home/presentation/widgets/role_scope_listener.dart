import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/common/auth/user_scope.dart';
import 'package:gbserp/core/di/service_locator.dart';
import 'package:gbserp/features/profile/domain/entities/user_profile.dart';
import 'package:gbserp/features/profile/presentation/cubit/profile_cubit.dart';

/// Wraps a role's app: when the profile comes from Odoo and its role works in another scope than
/// the one remembered (a salesperson who is now a zonal manager, say), it sets and remembers the
/// new scope — and [RoleHomePage] swaps in that role's app. Needs a [ProfileCubit] above it.
class RoleScopeListener extends StatelessWidget {
  final Widget child;

  const RoleScopeListener({super.key, required this.child});

  /// The scope a role works in: a zonal manager their zone, a divisional manager their division,
  /// everyone else their own orders.
  static WorkScope scopeOf(ProfileRole role) => switch (role) {
    ProfileRole.zonalManager => WorkScope.zone,
    ProfileRole.divisionalManager => WorkScope.division,
    _ => WorkScope.own,
  };

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => current.profile != null && previous.profile?.role != current.profile?.role,
      listener: (context, state) {
        final profile = state.profile!;
        final scope = scopeOf(profile.role);
        final userScope = sl<UserScope>();
        if (userScope.value != scope) userScope.set(profile.id, scope);
      },
      child: child,
    );
  }
}
