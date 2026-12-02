import 'package:dartz/dartz.dart';
import 'package:job_play/core/base/guard.dart';
import 'package:job_play/core/common/auth/auth_session.dart';
import 'package:job_play/core/common/auth/auth_tokens.dart';
import 'package:job_play/core/error/failures.dart';
import 'package:job_play/core/local/local_storage.dart';
import 'package:job_play/core/local/local_storage_key.dart';
import 'package:job_play/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:job_play/features/auth/data/models/auth_user_model.dart';
import 'package:job_play/features/auth/domain/entities/auth_user.dart';
import 'package:job_play/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final LocalStorage localStorage;
  final TokenStore tokenStore;
  final AuthSession authSession;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localStorage,
    required this.tokenStore,
    required this.authSession,
  });

  @override
  Future<Either<Failure, AuthUser>> signIn({required String username, required String password}) {
    return guard<AuthUser>(() async {
      final result = await remoteDataSource.signIn(username: username, password: password);
      await tokenStore.save(result.tokens);
      await localStorage.saveData(LocalStorageKey.authUser, result.user.toJson());
      await localStorage.saveData(LocalStorageKey.rememberedUsername, username);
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
  }
}
