import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/auth/domain/entities/password_reset_challenge.dart';
import 'package:gbserp/features/auth/domain/usecases/password_usecases.dart';

/// Where the forgot-password flow is: asking for the ID, waiting for the code (and the new
/// password), or done.
enum ForgotPasswordStep { enterId, enterCode, done }

class ForgotPasswordState extends Equatable {
  final ForgotPasswordStep step;
  final String username;
  final PasswordResetChallenge? challenge;
  final bool loading;
  final Failure? failure;

  /// Seconds before another code can be asked for; 0: now.
  final int resendIn;

  const ForgotPasswordState({
    this.step = ForgotPasswordStep.enterId,
    this.username = '',
    this.challenge,
    this.loading = false,
    this.failure,
    this.resendIn = 0,
  });

  ForgotPasswordState copyWith({
    ForgotPasswordStep? step,
    String? username,
    PasswordResetChallenge? challenge,
    bool? loading,
    Failure? Function()? failure,
    int? resendIn,
  }) => ForgotPasswordState(
    step: step ?? this.step,
    username: username ?? this.username,
    challenge: challenge ?? this.challenge,
    loading: loading ?? this.loading,
    failure: failure == null ? this.failure : failure(),
    resendIn: resendIn ?? this.resendIn,
  );

  @override
  List<Object?> get props => [step, username, challenge, loading, failure, resendIn];
}

/// Forgot password: the employee ID → a code to the account's phone or email → the code and a new
/// password → back to sign in.
class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit({required RequestPasswordResetUseCase requestReset, required ResetPasswordUseCase reset})
    : _requestReset = requestReset,
      _reset = reset,
      super(const ForgotPasswordState());

  final RequestPasswordResetUseCase _requestReset;
  final ResetPasswordUseCase _reset;
  Timer? _timer;

  /// Sends the code (again, when [username] is left out).
  Future<void> sendCode([String? username]) async {
    final id = (username ?? state.username).trim();
    emit(state.copyWith(username: id, loading: true, failure: () => null));
    final result = await _requestReset(username: id);
    if (isClosed) return;
    result.fold((failure) => emit(state.copyWith(loading: false, failure: () => failure)), (challenge) {
      // No code to type: a reset link went by email instead (Odoo). Nothing more to do here.
      if (challenge.codeLength == 0) {
        emit(
          state.copyWith(
            step: ForgotPasswordStep.done,
            challenge: challenge,
            loading: false,
            // A minute before the email can be sent again.
            resendIn: challenge.resendAfter.inSeconds,
          ),
        );
        _countDown();
        return;
      }
      emit(
        state.copyWith(
          step: ForgotPasswordStep.enterCode,
          challenge: challenge,
          loading: false,
          resendIn: challenge.resendAfter.inSeconds,
        ),
      );
      _countDown();
    });
  }

  Future<void> resetPassword({required String code, required String newPassword}) async {
    final challenge = state.challenge;
    if (challenge == null) return;
    emit(state.copyWith(loading: true, failure: () => null));
    final result = await _reset(challengeId: challenge.challengeId, code: code, newPassword: newPassword);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(loading: false, failure: () => failure)),
      (_) {
        _timer?.cancel();
        emit(state.copyWith(step: ForgotPasswordStep.done, loading: false));
      },
    );
  }

  /// Back to the ID, to use another one.
  void changeId() {
    _timer?.cancel();
    emit(ForgotPasswordState(username: state.username));
  }

  void _countDown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed || state.resendIn <= 1) {
        timer.cancel();
        if (!isClosed) emit(state.copyWith(resendIn: 0));
        return;
      }
      emit(state.copyWith(resendIn: state.resendIn - 1));
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
