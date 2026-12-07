import 'package:equatable/equatable.dart';
import 'package:secondary_sales/features/auth/domain/entities/auth_user.dart';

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

  /// Signed in on the phone without internet: saved data is shown and changes wait in the outbox
  /// until the server gives a real session (then this turns false by itself).
  final bool offline;

  const Authenticated(this.user, {this.offline = false});

  @override
  List<Object?> get props => [user, offline];
}

/// No one is signed in. [error] is why the last sign-in failed, when it did.
class Unauthenticated extends AuthState {
  final String? error;

  const Unauthenticated({this.error});

  @override
  List<Object?> get props => [error];
}
