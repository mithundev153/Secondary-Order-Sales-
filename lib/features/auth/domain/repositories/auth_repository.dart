import 'package:dartz/dartz.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/auth/domain/entities/auth_user.dart';

abstract class AuthRepository {
  /// Signs in on the server and keeps the session (tokens and user) on the phone. Needs internet:
  /// without it the sign-in fails with a [NetworkFailure].
  Future<Either<Failure, AuthUser>> signIn({required String username, required String password});

  /// The user of the session kept on the phone, or null when no one is signed in.
  Future<AuthUser?> signedInUser();

  /// Ends the session on the server (best effort) and clears it from the phone.
  Future<void> logout();
}
