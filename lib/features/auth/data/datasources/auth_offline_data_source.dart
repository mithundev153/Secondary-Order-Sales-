import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:secondary_sales/core/utils/password_hasher.dart';
import 'package:secondary_sales/features/auth/data/models/auth_user_model.dart';

/// What checking a sign-in on the phone found.
enum OfflineSignInCheck {
  /// Username and password match the last online sign-in.
  ok,

  /// No online sign-in was kept for this username on this phone.
  unknownAccount,

  /// The username is known, the password is not the one it signed in with.
  wrongPassword,

  /// The last online sign-in is older than the limit: the account must be checked online again.
  expired,

  /// Too many wrong passwords in a row: what was kept is deleted, online sign-in only.
  locked,
}

class OfflineSignInResult {
  final OfflineSignInCheck check;
  final AuthUserModel? user;

  const OfflineSignInResult(this.check, [this.user]);
}

/// Lets the last account that signed in online on this phone sign in again without internet.
///
/// Only a salted PBKDF2 hash of the password is kept (in the phone's secure storage, with the
/// user's profile) — never the password. One account at a time: a new online sign-in replaces it.
abstract class AuthOfflineDataSource {
  /// After every successful online sign-in.
  Future<void> remember({required String username, required String password, required AuthUserModel user});

  Future<OfflineSignInResult> check({required String username, required String password});

  /// When the server says the password is wrong (it was changed), so the old one stops working
  /// offline too.
  Future<void> forget();
}

class AuthOfflineDataSourceImpl implements AuthOfflineDataSource {
  AuthOfflineDataSourceImpl({
    FlutterSecureStorage storage = const FlutterSecureStorage(),
    this.maxAge = const Duration(days: 30),
    this.maxWrongTries = 5,
    this.iterations = PasswordHasher.defaultIterations,
  }) : _storage = storage;

  final FlutterSecureStorage _storage;

  /// How long after the last online sign-in an offline one is still allowed.
  final Duration maxAge;

  /// Wrong passwords in a row before what is kept is deleted.
  final int maxWrongTries;

  final int iterations;

  static const _key = 'offlineSignIn';

  @override
  Future<void> remember({required String username, required String password, required AuthUserModel user}) async {
    final salt = PasswordHasher.salt();
    final hash = await PasswordHasher.derive(password, salt, iterations: iterations);
    await _write({
      'username': _normalize(username),
      'salt': base64Encode(salt),
      'hash': base64Encode(hash),
      'iterations': iterations,
      'signed_in_at': DateTime.now().toIso8601String(),
      'wrong_tries': 0,
      'user': user.toJson(),
    });
  }

  @override
  Future<OfflineSignInResult> check({required String username, required String password}) async {
    final saved = await _read();
    if (saved == null || saved['username'] != _normalize(username)) {
      return const OfflineSignInResult(OfflineSignInCheck.unknownAccount);
    }

    final signedInAt = DateTime.tryParse(saved['signed_in_at'] as String? ?? '');
    if (signedInAt == null || DateTime.now().difference(signedInAt) > maxAge) {
      return const OfflineSignInResult(OfflineSignInCheck.expired);
    }

    final hash = await PasswordHasher.derive(
      password,
      base64Decode(saved['salt'] as String),
      iterations: saved['iterations'] as int? ?? iterations,
    );
    if (!PasswordHasher.same(hash, base64Decode(saved['hash'] as String))) {
      final tries = (saved['wrong_tries'] as int? ?? 0) + 1;
      if (tries >= maxWrongTries) {
        await forget();
        return const OfflineSignInResult(OfflineSignInCheck.locked);
      }
      await _write({...saved, 'wrong_tries': tries});
      return const OfflineSignInResult(OfflineSignInCheck.wrongPassword);
    }

    if (saved['wrong_tries'] != 0) await _write({...saved, 'wrong_tries': 0});
    final user = saved['user'];
    if (user is! Map<String, dynamic>) return const OfflineSignInResult(OfflineSignInCheck.unknownAccount);
    return OfflineSignInResult(OfflineSignInCheck.ok, AuthUserModel.fromJson(user));
  }

  @override
  Future<void> forget() => _storage.delete(key: _key);

  static String _normalize(String username) => username.trim().toLowerCase();

  Future<Map<String, dynamic>?> _read() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null) return null;
      final json = jsonDecode(raw);
      return json is Map<String, dynamic> ? json : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _write(Map<String, dynamic> json) => _storage.write(key: _key, value: jsonEncode(json));
}
