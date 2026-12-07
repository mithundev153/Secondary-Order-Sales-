import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/error/error_text.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/features/auth/domain/usecases/get_signed_in_user_usecase.dart';
import 'package:secondary_sales/features/auth/domain/usecases/logout_usecase.dart';
import 'package:secondary_sales/features/auth/domain/usecases/offline_session_usecase.dart';
import 'package:secondary_sales/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_event.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_state.dart';

/// Who is signed in, for the whole app: one instance (a DI singleton) provided above the navigator,
/// so the splash, login and dashboard pages — and the session-expiry path — share it.
///
/// Without internet, sign-in falls back to the phone ([Authenticated.offline]); each [reconnects]
/// tick then tries to swap that for a real session, quietly.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInUseCase signInUseCase;
  final GetSignedInUserUseCase getSignedInUserUseCase;
  final LogoutUseCase logoutUseCase;
  final OfflineSessionUseCase? offlineSessionUseCase;

  StreamSubscription<void>? _reconnectSub;
  bool _resuming = false;

  AuthBloc({
    required this.signInUseCase,
    required this.getSignedInUserUseCase,
    required this.logoutUseCase,
    this.offlineSessionUseCase,
    Stream<void>? reconnects,
  }) : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<LogoutRequested>(_onLogoutRequested);
    on<AuthSessionExpired>((event, emit) => emit(const Unauthenticated(error: ErrorText.sessionExpired)));
    on<AuthReconnected>(_onReconnected);

    _reconnectSub = reconnects?.listen((_) => add(const AuthReconnected()));
  }

  Future<void> _onCheckRequested(AuthCheckRequested event, Emitter<AuthState> emit) async {
    final user = await getSignedInUserUseCase();
    emit(user == null ? const Unauthenticated() : Authenticated(user));
  }

  Future<void> _onLoginSubmitted(LoginSubmitted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await signInUseCase(username: event.username, password: event.password);
    result.fold(
      (failure) => emit(Unauthenticated(error: failure.message)),
      (user) => emit(Authenticated(user, offline: offlineSessionUseCase?.isActive ?? false)),
    );
  }

  Future<void> _onLogoutRequested(LogoutRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    await logoutUseCase();
    emit(const Unauthenticated());
  }

  Future<void> _onReconnected(AuthReconnected event, Emitter<AuthState> emit) async {
    final current = state;
    final offlineSession = offlineSessionUseCase;
    if (current is! Authenticated || !current.offline || offlineSession == null || _resuming) return;

    _resuming = true;
    try {
      final result = await offlineSession.resume();
      if (state != current) return; // logged out meanwhile
      result.fold(
        (failure) {
          if (failure is NetworkFailure) return; // not reachable yet — the next tick tries again
          // E.g. the password was changed on the server: sign in again.
          emit(const Unauthenticated(error: ErrorText.sessionExpired));
        },
        (user) => emit(Authenticated(user)),
      );
    } finally {
      _resuming = false;
    }
  }

  @override
  Future<void> close() async {
    await _reconnectSub?.cancel();
    return super.close();
  }
}
