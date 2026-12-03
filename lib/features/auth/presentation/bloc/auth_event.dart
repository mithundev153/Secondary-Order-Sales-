import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// App start: is a session kept on the phone?
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class LoginSubmitted extends AuthEvent {
  final String username;
  final String password;

  const LoginSubmitted({required this.username, required this.password});

  @override
  List<Object?> get props => [username, password];
}

class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}

/// The server stopped accepting the session (a refresh was refused). `SessionExpiryHandler` has
/// already cleared it and opened sign-in; this brings the bloc in line.
class AuthSessionExpired extends AuthEvent {
  const AuthSessionExpired();
}

/// The server may be reachable again: an offline session tries to become a real one.
class AuthReconnected extends AuthEvent {
  const AuthReconnected();
}
