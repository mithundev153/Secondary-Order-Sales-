import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:secondary_sales/core/base/guard.dart';
import 'package:secondary_sales/core/common/auth/auth_session.dart';
import 'package:secondary_sales/core/common/auth/auth_tokens.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/core/local/local_storage.dart';
import 'package:secondary_sales/core/local/local_storage_key.dart';
import 'package:secondary_sales/core/offline/offline_account.dart';
import 'package:secondary_sales/features/auth/data/datasources/auth_offline_data_source.dart';
import 'package:secondary_sales/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:secondary_sales/features/auth/data/models/auth_user_model.dart';
import 'package:secondary_sales/features/auth/domain/entities/auth_user.dart';
import 'package:secondary_sales/features/auth/domain/repositories/auth_repository.dart';

/// Failure tokens of an offline sign-in; `ErrorText` turns them into words.
abstract final class OfflineSignInError {
  static const unavailable = 'offlineLoginUnavailable';
  static const wrongPassword = 'offlineLoginWrongPassword';
  static const expired = 'offlineLoginExpired';
  static const locked = 'offlineLoginLocked';
}

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final LocalStorage localStorage;
  final TokenStore tokenStore;
  final AuthSession authSession;

  /// Ties the offline data to the account (cleared on log out, kept across a session expiry).
  final OfflineAccount? offlineAccount;

  /// Checks a sign-in on the phone when the server can't be reached.
  final AuthOfflineDataSource? offlineDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localStorage,
    required this.tokenStore,
    required this.authSession,
    this.offlineAccount,
    this.offlineDataSource,
  });

  /// The sign-in of an offline session, kept in memory only (never on disk), to get a real
  /// session from the server once it can be reached. Null when the session is a normal one.
  ({String username, String password})? _offlineCredentials;

  @override
  bool get isOfflineSession => _offlineCredentials != null;

  @override
  Future<Either<Failure, AuthUser>> signIn({required String username, required String password}) async {
    final online = await _signInOnline(username: username, password: password);
    final offline = offlineDataSource;
    if (offline == null) return online;

    return online.fold<Future<Either<Failure, AuthUser>>>((failure) async {
      // No answer from the server: check on the phone instead.
      if (failure is NetworkFailure) return _signInOffline(offline, username: username, password: password);
      // The server turned the password down (it may have been changed): the old one stops working offline too.
      if (failure is ServerFailure) await offline.forget();
      return Left(failure);
    }, (user) async => Right(user));
  }

  @override
  Future<Either<Failure, AuthUser>> resumeOnlineSession() async {
    final credentials = _offlineCredentials;
    if (credentials == null) return const Left(ValidationFailure('noOfflineSession'));

    final result = await _signInOnline(username: credentials.username, password: credentials.password);
    return result.fold<Future<Either<Failure, AuthUser>>>((failure) async {
      // Still unreachable: stay offline and try again later. Anything else ends the offline session.
      if (failure is! NetworkFailure) {
        _offlineCredentials = null;
        await localStorage.deleteData(LocalStorageKey.authUser);
        if (failure is ServerFailure) await offlineDataSource?.forget();
      }
      return Left(failure);
    }, (user) async => Right(user));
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
    _offlineCredentials = null;
    final tokens = await tokenStore.read();
    if (tokens != null) await remoteDataSource.logout(refreshToken: tokens.refreshToken);
    await tokenStore.clear();
    await localStorage.deleteData(LocalStorageKey.authUser);
    await offlineAccount?.clear();
    // The offline sign-in is kept on purpose: the same person can sign in tomorrow without internet.
  }

  Future<Either<Failure, AuthUser>> _signInOnline({required String username, required String password}) {
    return guard<AuthUser>(() async {
      final result = await remoteDataSource.signIn(username: username, password: password);
      await tokenStore.save(result.tokens);
      await localStorage.saveData(LocalStorageKey.authUser, result.user.toJson());
      await localStorage.saveData(LocalStorageKey.rememberedUsername, username);
      _offlineCredentials = null;
      await offlineAccount?.claim(result.user.id.toString());
      // Hashing takes a moment; the user doesn't wait for it.
      unawaited(
        offlineDataSource
            ?.remember(username: username, password: password, user: result.user)
            .catchError((Object _) {}),
      );
      return result.user;
    });
  }

  Future<Either<Failure, AuthUser>> _signInOffline(
    AuthOfflineDataSource offline, {
    required String username,
    required String password,
  }) async {
    final OfflineSignInResult result;
    try {
      result = await offline.check(username: username, password: password);
    } catch (_) {
      return const Left(ValidationFailure(OfflineSignInError.unavailable));
    }

    final user = result.user;
    switch (result.check) {
      case OfflineSignInCheck.ok when user != null:
        _offlineCredentials = (username: username, password: password);
        await localStorage.saveData(LocalStorageKey.authUser, user.toJson());
        await offlineAccount?.claim(user.id.toString());
        return Right(user);
      case OfflineSignInCheck.wrongPassword:
        return const Left(ValidationFailure(OfflineSignInError.wrongPassword));
      case OfflineSignInCheck.expired:
        return const Left(ValidationFailure(OfflineSignInError.expired));
      case OfflineSignInCheck.locked:
        return const Left(ValidationFailure(OfflineSignInError.locked));
      case OfflineSignInCheck.ok:
      case OfflineSignInCheck.unknownAccount:
        return const Left(ValidationFailure(OfflineSignInError.unavailable));
    }
  }
}
