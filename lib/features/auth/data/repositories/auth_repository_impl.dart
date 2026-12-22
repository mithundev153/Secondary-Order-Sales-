import 'package:dartz/dartz.dart';
import 'package:gbserp/core/base/guard.dart';
import 'package:gbserp/core/common/auth/auth_session.dart';
import 'package:gbserp/core/common/auth/auth_tokens.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/core/local/local_storage.dart';
import 'package:gbserp/core/local/local_storage_key.dart';
import 'package:gbserp/core/offline/offline_account.dart';
import 'package:gbserp/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:gbserp/features/auth/data/models/auth_user_model.dart';
import 'package:gbserp/features/auth/domain/entities/auth_user.dart';
import 'package:gbserp/features/auth/domain/entities/password_reset_challenge.dart';
import 'package:gbserp/features/auth/domain/repositories/auth_repository.dart';

/// Sign-in on the server only. The session (tokens and user) is kept on the phone so the app opens
/// signed in next time; signing in itself needs internet.
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final LocalStorage localStorage;
  final TokenStore tokenStore;
  final AuthSession authSession;

  /// Ties the data saved on the phone (orders, outbox) to the account: another person signing in
  /// on the same phone doesn't see the last one's. Cleared on log out.
  final OfflineAccount? offlineAccount;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localStorage,
    required this.tokenStore,
    required this.authSession,
    this.offlineAccount,
  });

  @override
  Future<Either<Failure, AuthUser>> signIn({required String username, required String password}) {
    return guard<AuthUser>(() async {
      final result = await remoteDataSource.signIn(username: username, password: password);
      await tokenStore.save(result.tokens);
      await localStorage.saveData(LocalStorageKey.authUser, result.user.toJson());
      await localStorage.saveData(LocalStorageKey.rememberedUsername, username);
      await offlineAccount?.claim(result.user.id.toString());
      return result.user;
    });
  }

  @override
  Future<AuthUser?> signedInUser() async {
    try {
      if (!await authSession.isSignedIn()) return null;
      final json = await localStorage.getData<Map<String, dynamic>>(LocalStorageKey.authUser);
      return json == null ? null : AuthUserModel.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> logout() async {
    final tokens = await tokenStore.read();
    if (tokens != null) await remoteDataSource.logout(refreshToken: tokens.refreshToken);
    await tokenStore.clear();
    await localStorage.deleteData(LocalStorageKey.authUser);
    await offlineAccount?.clear();
  }

  @override
  Future<Either<Failure, PasswordResetChallenge>> requestPasswordReset({required String username}) =>
      guard(() => remoteDataSource.requestPasswordReset(username: username));

  @override
  Future<Either<Failure, Unit>> resetPassword({
    required String challengeId,
    required String code,
    required String newPassword,
  }) => guard(() async {
    await remoteDataSource.resetPassword(challengeId: challengeId, code: code, newPassword: newPassword);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> changePassword({required String currentPassword, required String newPassword}) =>
      guard(() async {
        await remoteDataSource.changePassword(currentPassword: currentPassword, newPassword: newPassword);
        return unit;
      });
}
