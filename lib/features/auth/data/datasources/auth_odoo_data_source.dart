import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:gbserp/core/common/auth/auth_tokens.dart';
import 'package:gbserp/core/error/exceptions.dart';
import 'package:gbserp/core/network/environment.dart';
import 'package:gbserp/core/odoo/odoo_client.dart';
import 'package:gbserp/env.dart';
import 'package:gbserp/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:gbserp/features/auth/data/models/auth_user_model.dart';
import 'package:gbserp/features/auth/data/models/login_response_model.dart';
import 'package:gbserp/features/auth/domain/entities/password_reset_challenge.dart';

/// Sign-in on Odoo itself, with the user's own Odoo login and password.
///
/// The External JSON-2 API has no sign-in (it works with an API key), so the password is checked
/// by Odoo's web login, `/web/session/authenticate`, as the Odoo web page does. The Odoo user id
/// becomes the app user's id, so the orders the app makes carry the right salesperson.
///
/// * Change password: signs in with the current password, then `res.users.change_password` in that
///   session, so it is the user's own password that changes.
/// * Forgot password: with the API key, Odoo emails the user its reset link (the
///   `action_reset_password` of the web's "Reset Password"); there is no code to type.
class AuthOdooDataSource implements AuthRemoteDataSource {
  AuthOdooDataSource({Dio? dio, String? database, OdooClient? odoo, Future<String?> Function()? currentLogin})
    : _database = database ?? Env.odooDb,
      _odoo = odoo,
      _currentLogin = currentLogin,
      _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: Env.odooUrl.isNotEmpty ? Env.odooUrl : EnvironmentConfig.baseUrl,
              connectTimeout: const Duration(seconds: 20),
              receiveTimeout: const Duration(seconds: 30),
              sendTimeout: const Duration(seconds: 20),
              contentType: Headers.jsonContentType,
              validateStatus: (_) => true,
            ),
          );

  final Dio _dio;
  final String _database;
  final OdooClient? _odoo;
  final Future<String?> Function()? _currentLogin;

  /// The database found on the server when none was given (ODOO_DB).
  String? _foundDatabase;

  /// An Odoo session has no tokens for the app's own API; these only mark the app as signed in.
  static const _sessionMark = 'odoo-session';

  @override
  Future<LoginResponseModel> signIn({required String username, required String password}) async {
    final (info, _) = await _authenticate(username.trim(), password);
    final uid = info['uid'] as int;

    var name = '${info['name'] ?? ''}';
    var login = '${info['username'] ?? username.trim()}';
    var phone = '';

    // Best effort, with the API key: the phone number (and the full name) from the user's record.
    final odoo = _odoo;
    if (odoo != null && odoo.isConfigured) {
      try {
        final rows = await odoo.read('res.users', [uid], fields: const ['name', 'login', 'phone']);
        if (rows.isNotEmpty) {
          final row = rows.first;
          if (row['name'] is String) name = row['name'] as String;
          if (row['login'] is String) login = row['login'] as String;
          if (row['phone'] is String) phone = row['phone'] as String;
        }
      } catch (_) {
        // Signing in doesn't wait on this.
      }
    }

    return LoginResponseModel(
      tokens: AuthTokens(
        accessToken: '$_sessionMark:$uid',
        refreshToken: _sessionMark,
        accessExpiry: DateTime.now().add(const Duration(days: 365)),
      ),
      user: AuthUserModel(
        id: uid,
        name: name.isEmpty ? login : name,
        login: login,
        role: 'salesperson',
        roleName: 'Salesperson',
        phone: phone,
      ),
    );
  }

  @override
  Future<void> logout({required String refreshToken}) async {
    // Nothing to end on the server: the app keeps no Odoo session.
  }

  // --- Passwords -------------------------------------------------------------------------------

  /// Odoo emails the user a link to set a new password (the web's "Reset Password",
  /// `res.users.action_reset_password`, which sends at once and raises if the mail server
  /// fails). The challenge it returns has no code ([PasswordResetChallenge.codeLength] 0): the
  /// forgot-password page then says "check your email".
  ///
  /// The account is found by its login or its email. Failures come back as tokens the page puts
  /// in words: `resetNoUser`, `resetNoEmail`, `resetMailFailed`, `resetUnavailable`.
  @override
  Future<PasswordResetChallenge> requestPasswordReset({required String username}) async {
    final odoo = _odoo;
    if (odoo == null || !odoo.isConfigured) throw ServerException('resetUnavailable');
    final id = username.trim();
    try {
      final users = await odoo.searchRead(
        'res.users',
        domain: [
          '|',
          ['login', '=ilike', id],
          ['email', '=ilike', id],
        ],
        fields: const ['email', 'login'],
        limit: 1,
      );
      if (users.isEmpty) throw ServerException('resetNoUser');
      final user = users.first;
      final email = user['email'] is String ? (user['email'] as String).trim() : '';
      if (email.isEmpty) throw ServerException('resetNoEmail');
      developer.log('Password reset email for user ${user['id']}', name: 'odoo');
      await odoo.call('res.users', 'action_reset_password', ids: [user['id'] as int]);
      return PasswordResetChallenge(challengeId: 'email', sentTo: _maskEmail(email), codeLength: 0);
    } on OdooException catch (e) {
      if (e.transportToken != null) throw NetworkException(e.transportToken!);
      developer.log('Password reset failed: ${e.message}', name: 'odoo');
      final text = e.message.toLowerCase();
      // No auth_signup (the method is missing) or resets switched off on the server.
      if (text.contains('action_reset_password') || text.contains('reset password is disabled')) {
        throw ServerException('resetUnavailable');
      }
      if (text.contains('mail') || text.contains('smtp') || text.contains('connection')) {
        throw ServerException('resetMailFailed');
      }
      throw ServerException(e.message.isEmpty ? 'resetMailFailed' : e.message);
    }
  }

  /// Odoo resets through the emailed link, not with a code.
  @override
  Future<void> resetPassword({required String challengeId, required String code, required String newPassword}) =>
      throw ServerException('resetByLink');

  /// Signs in with [currentPassword] (which also checks it), then changes the password in that
  /// session: `res.users.change_password` changes the signed-in user's own password.
  @override
  Future<void> changePassword({required String currentPassword, required String newPassword}) async {
    final login = await _currentLogin?.call();
    if (login == null || login.isEmpty) throw ServerException('Sign in again, then change the password');

    final (_, cookie) = await _authenticate(login, currentPassword, wrongPassword: 'wrongCurrentPassword');
    if (cookie == null) throw ServerException('Could not change the password');

    final db = await _databaseName();
    await _jsonRpc(
      '/web/dataset/call_kw/res.users/change_password',
      {
        'model': 'res.users',
        'method': 'change_password',
        'args': [currentPassword, newPassword],
        'kwargs': <String, dynamic>{},
      },
      cookie: cookie,
      db: db,
    );
  }

  // --- Odoo web routes -------------------------------------------------------------------------

  /// `/web/session/authenticate`: the session info (uid, name, username…) and the session cookie.
  Future<(Map<String, dynamic>, String?)> _authenticate(
    String login,
    String password, {
    String wrongPassword = 'wrongCredentials',
  }) async {
    final db = await _databaseName();
    final response = await _post('/web/session/authenticate', {'db': db, 'login': login, 'password': password}, db: db);
    final result = _result(response, wrongPassword: wrongPassword);

    final uid = result is Map ? result['uid'] : null;
    // No uid: two-factor sign-in is on for this user, or the password is wrong.
    if (uid is! int || uid <= 0) throw ServerException(wrongPassword);

    final cookie = response.headers['set-cookie']
        ?.expand((header) => header.split(';'))
        .map((part) => part.trim())
        .where((part) => part.startsWith('session_id='))
        .firstOrNull;
    return (Map<String, dynamic>.from(result as Map), cookie);
  }

  /// ODOO_DB when given; otherwise the server's only database.
  Future<String> _databaseName() async {
    if (_database.isNotEmpty) return _database;
    final known = _foundDatabase;
    if (known != null) return known;

    const needDb = 'Set the Odoo database name: ODOO_DB in odoo.json';
    final Object? list;
    try {
      list = await _jsonRpc('/web/database/list', const {});
    } on ServerException {
      throw ServerException(needDb);
    }
    final names = [if (list is List) ...list.map((e) => '$e')];
    if (names.length == 1) return _foundDatabase = names.first;
    throw ServerException(names.isEmpty ? needDb : 'Several Odoo databases (${names.join(', ')}): set ODOO_DB to one');
  }

  Future<Object?> _jsonRpc(String path, Map<String, dynamic> params, {String? cookie, String? db}) async =>
      _result(await _post(path, params, cookie: cookie, db: db));

  /// A JSON-RPC POST. With [db], the request is tied to that database (`?db=` and the
  /// X-Odoo-Database header): on a server with several databases Odoo otherwise runs the route
  /// without one, and modules that read `request.env` during sign-in fail.
  Future<Response<dynamic>> _post(String path, Map<String, dynamic> params, {String? cookie, String? db}) async {
    try {
      return await _dio.post<dynamic>(
        path,
        queryParameters: {'db': ?db},
        data: {'jsonrpc': '2.0', 'method': 'call', 'params': params},
        options: Options(headers: {'Cookie': ?cookie, 'X-Odoo-Database': ?db, 'User-Agent': 'GBSERP-mobile'}),
      );
    } on DioException catch (e) {
      throw NetworkException(switch (e.type) {
        DioExceptionType.connectionTimeout => 'errorOnConnectionTimeout',
        DioExceptionType.sendTimeout => 'errorOnSendTimeout',
        DioExceptionType.receiveTimeout => 'errorOnReceiveTimeout',
        _ => 'errorOnConnectivity',
      });
    }
  }

  /// A JSON-RPC answer's `result`, or the error Odoo gave as a [ServerException].
  static Object? _result(Response<dynamic> response, {String wrongPassword = 'wrongCredentials'}) {
    final status = response.statusCode ?? 0;
    final body = response.data;
    if (status == 404) throw ServerException('dioNotFound');
    if (body is! Map) throw ServerException('dioInternalServerError');

    final error = body['error'];
    if (error is Map) {
      final data = error['data'];
      final name = data is Map ? '${data['name'] ?? ''}' : '';
      final message = data is Map ? '${data['message'] ?? ''}' : '${error['message'] ?? ''}';
      if (name.contains('AccessDenied') || message.toLowerCase().contains('wrong login')) {
        throw ServerException(wrongPassword);
      }
      throw ServerException(message.isNotEmpty ? message : 'dioInternalServerError');
    }
    return body['result'];
  }

  /// "rahim.ahmed@genweb2.com" → "ra•••@genweb2.com".
  static String _maskEmail(String email) {
    final at = email.indexOf('@');
    if (at < 1) return email;
    final head = email.substring(0, at.clamp(0, 2));
    return '$head•••${email.substring(at)}';
  }
}
