import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:job_play/core/error/error_text.dart';
import 'package:job_play/features/auth/domain/usecases/get_signed_in_user_usecase.dart';
import 'package:job_play/features/auth/domain/usecases/logout_usecase.dart';
import 'package:job_play/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:job_play/features/auth/presentation/bloc/auth_event.dart';
import 'package:job_play/features/auth/presentation/bloc/auth_state.dart';

/// Who is signed in, for the whole app: one instance (a DI singleton) provided above the navigator,
/// so the splash, login and dashboard pages — and the session-expiry path — share it.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInUseCase signInUseCase;
  final GetSignedInUserUseCase getSignedInUserUseCase;
  final LogoutUseCase logoutUseCase;

  AuthBloc({required this.signInUseCase, required this.getSignedInUserUseCase, required this.logoutUseCase})
    : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<LogoutRequested>(_onLogoutRequested);
    on<AuthSessionExpired>((event, emit) => emit(const Unauthenticated(error: ErrorText.sessionExpired)));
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
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onLogoutRequested(LogoutRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    await logoutUseCase();
    emit(const Unauthenticated());
  }
}
