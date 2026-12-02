import 'package:dartz/dartz.dart';
import 'package:job_play/core/error/failures.dart';
import 'package:job_play/features/auth/domain/entities/auth_user.dart';

abstract class AuthRepository {
  /// Signs in and keeps the session (tokens and user) on the phone.
  Future<Either<Failure, AuthUser>> signIn({required String username, required String password});

  /// The user of the session kept on the phone, or null when no one is signed in.
  Future<AuthUser?> signedInUser();

  /// Ends the session on the server (best effort) and clears it from the phone.
  Future<void> logout();
}
