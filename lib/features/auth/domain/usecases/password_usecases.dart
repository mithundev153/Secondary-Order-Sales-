import 'package:dartz/dartz.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/auth/domain/entities/password_reset_challenge.dart';
import 'package:gbserp/features/auth/domain/repositories/auth_repository.dart';

/// Forgot password, step 1: a code is sent to the account's phone or email.
class RequestPasswordResetUseCase {
  RequestPasswordResetUseCase(this.repository);

  final AuthRepository repository;

  Future<Either<Failure, PasswordResetChallenge>> call({required String username}) =>
      repository.requestPasswordReset(username: username.trim());
}

/// Forgot password, step 2: the code and the new password.
class ResetPasswordUseCase {
  ResetPasswordUseCase(this.repository);

  final AuthRepository repository;

  Future<Either<Failure, Unit>> call({
    required String challengeId,
    required String code,
    required String newPassword,
  }) => repository.resetPassword(challengeId: challengeId, code: code.trim(), newPassword: newPassword);
}

/// Signed in: a new password in place of the current one.
class ChangePasswordUseCase {
  ChangePasswordUseCase(this.repository);

  final AuthRepository repository;

  Future<Either<Failure, Unit>> call({required String currentPassword, required String newPassword}) =>
      repository.changePassword(currentPassword: currentPassword, newPassword: newPassword);
}
