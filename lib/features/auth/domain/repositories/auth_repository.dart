import 'package:dartz/dartz.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/features/auth/domain/entities/auth_user.dart';

abstract class AuthRepository {
  /// Signs in and keeps the session (tokens and user) on the phone. Without internet, the last
  /// account that signed in online on this phone is checked on the phone instead, and opens an
  /// offline session ([isOfflineSession]).
  Future<Either<Failure, AuthUser>> signIn({required String username, required String password});

  /// Signed in on the phone only: no session on the server yet, so reads come from what was saved
  /// and changes wait in the outbox.
  bool get isOfflineSession;

  /// Turns an offline session into a real one once the server can be reached. A [NetworkFailure]
  /// means "not yet"; any other failure ends the offline session (e.g. the password was changed).
  Future<Either<Failure, AuthUser>> resumeOnlineSession();

  /// The user of the session kept on the phone, or null when no one is signed in.
  Future<AuthUser?> signedInUser();

  /// Ends the session on the server (best effort) and clears it from the phone.
  Future<void> logout();
}
