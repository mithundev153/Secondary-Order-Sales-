import 'package:equatable/equatable.dart';
import 'package:job_play/features/auth/domain/entities/auth_user.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Not checked yet (splash).
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Signing in or out.
class AuthLoading extends AuthState {
  const AuthLoading();
}

class Authenticated extends AuthState {
  final AuthUser user;

  const Authenticated(this.user);

  @override
  List<Object?> get props => [user];
}

/// No one is signed in. [error] is why the last sign-in failed, when it did.
class Unauthenticated extends AuthState {
  final String? error;

  const Unauthenticated({this.error});

  @override
  List<Object?> get props => [error];
}
