import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:secondary_sales/core/common/auth/auth_api.dart';
import 'package:secondary_sales/core/common/auth/auth_tokens.dart';
import 'package:secondary_sales/core/network/api_endpoints.dart';
import 'package:secondary_sales/core/network/environment.dart';
import 'package:secondary_sales/core/network/error_interceptor.dart';

/// Signs requests with the session's access token and keeps the session alive.
///
/// An access token about to expire is refreshed before the request goes out, and a 401 the server
/// sends anyway is answered with one refresh and one retry. However many requests are out at once,
/// they share a single refresh, and the session ends at most once:
///
/// - The server refusing the refresh ends the session. The requests waiting on that refresh, and
///   any the ended session's pages make after it, fail here without being sent — each would only
///   come back 401 — and the refused refresh token is never sent again.
/// - A refresh that got no answer — no network, a timeout, the server failing — ends nothing: the
///   request fails the way it would have, and the user stays signed in.
/// - A 401 for an access token that a refresh has renewed since the request went out is retried
///   with the renewed one, without refreshing again.
///
/// Requests that were already on the wire when the session ended — a screen's parallel requests,
/// sent together before the first 401 came back — still come back 401: nothing recalls a request
/// once it is sent. They join the one refresh, and are failed rather than retried when it is
/// refused. Outside production the log says which of them those are.
class RequestInterceptor extends Interceptor {
  RequestInterceptor({
    required this.tokenStore,
    required this.authApi,
    required this.mainDio,
    required this.onSessionExpired,
    this.proactiveBuffer = const Duration(seconds: 60),
  });

  final TokenStore tokenStore;
  final AuthApi authApi;
  final Dio mainDio;
  final Future<void> Function() onSessionExpired;
  final Duration proactiveBuffer;

  Future<AuthTokens>? _refreshFuture;

  /// The refresh token the server last refused. While the session it belonged to is being ended
  /// it may still be stored, and a request finding it there fails without going out.
  String? _refusedRefreshToken;

  /// Whether the session was ended by a refusal and no one has signed in since. Until someone
  /// does, a request that finds no tokens is one of the ended session's — made by a page on its
  /// way out, or still getting ready when the session ended — and is not sent: it would only come
  /// back 401. Sign-in and the other calls made before it are never stopped, as they skip this
  /// interceptor.
  bool _endedByRefusal = false;

  /// The ending of [_refusedRefreshToken]'s session, shared by every request that ran into the
  /// refusal, so the session ends once however many of them there were.
  Future<void>? _sessionEnding;

  /// The last refresh saved over the session: the access token it replaced, and what replaced it.
  ({String replaced, AuthTokens renewed})? _lastRenewal;

  static const _kRetried = '__auth_retried_once__';
  static const _kSkipAuth = '__skip_auth__';

  /// The access token a request went out with, so its 401 can tell a token that has been renewed
  /// since from one the server has just refused.
  static const _kSentAccessToken = '__auth_sent_access_token__';

  /// Called before there is a session: they sign one in, or recover the account.
  static const _publicPaths = {
    ApiEndpoints.registerDevice,
    ApiEndpoints.forgotPassword,
    ApiEndpoints.verifyForgotPasswordOtp,
  };

  bool _shouldSkip(RequestOptions o) {
    final skip = o.extra[_kSkipAuth] == true;

    if (skip) return true;

    final p = o.path;
    return p.contains('/auth/refresh') || p.contains('/signin') || p.contains('/login') || _publicPaths.contains(p);
  }

  /// Logging out ends the session itself and opens sign-in once it is done, so a 401 on the
  /// logout request must not end the session and open sign-in a second time.
  bool _endsSession(RequestOptions o) => o.path != ApiEndpoints.logout;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      options.headers["Accept"] = "application/json";
      options.headers["Content-Type"] = "application/json";

      if (_shouldSkip(options)) return handler.next(options);

      final tokens = await _tokensFor();
      if (tokens != null) {
        options.headers["Authorization"] = "Bearer ${tokens.accessToken}";
        options.extra[_kSentAccessToken] = tokens.accessToken;
      }

      handler.next(options);
    } on _RefreshRefused {
      await _endSession(options);
      _debugLog('[AUTH] ${_describeRequest(options)} not sent: its session has ended');
      handler.reject(_notSent(options));
    } catch (e) {
      handler.next(options);
    }
  }

  /// A valid access token for a connection outside Dio — the socket's handshake: the stored one,
  /// refreshed first when about to expire, sharing the one refresh with every request. Null when
  /// no one is signed in or the session is over (a request then ends it, as usual).
  Future<String?> accessToken() async {
    try {
      return (await _tokensFor())?.accessToken;
    } on _RefreshRefused {
      return null;
    } catch (_) {
      return null;
    }
  }

  /// The tokens a request goes out with: the stored ones, refreshed first when about to expire.
  ///
  /// Null when no one is signed in, and the request goes out unsigned, as one made before sign-in
  /// does. Throws [_RefreshRefused] when the session is known to be over.
  Future<AuthTokens?> _tokensFor() async {
    final refused = await _settleRefresh();
    final tokens = await tokenStore.read();

    /// The refresh this request waited on was refused. Unless another session has taken over
    /// meanwhile, there is nothing left to sign it with.
    if (refused != null && (tokens == null || tokens.refreshToken == refused)) throw _RefreshRefused(refused);

    if (tokens == null) {
      if (_endedByRefusal) throw _RefreshRefused(_refusedRefreshToken ?? '');

      return null;
    }

    if (tokens.refreshToken == _refusedRefreshToken) throw _RefreshRefused(tokens.refreshToken);

    /// Someone other than the refused session is signed in.
    _endedByRefusal = false;

    if (!tokens.isExpiringSoon(proactiveBuffer)) return tokens;

    try {
      return await _refreshSingleFlight(tokens);
    } on _RefreshRefused {
      rethrow;
    } catch (_) {
      /// The refresh got no answer. The request goes out with the token it has and fails however
      /// the network makes it fail; the session is not ended over it.
      return tokens;
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final req = err.requestOptions;

    if (!_isRefusedAccessToken(err) || _shouldSkip(req)) {
      return handler.next(err);
    }

    /// The refused token's own expiry goes in the log: still ahead means the server ended the
    /// session early, on its side, and nothing on this device could have seen it coming.
    final sentToken = req.extra[_kSentAccessToken];
    _debugLog(
      '[AUTH][401] ${_describeRequest(req)}\n'
      'access token: ${sentToken is String ? _describeToken(sentToken) : 'none sent'}',
    );

    try {
      final refused = await _settleRefresh();
      final tokens = await tokenStore.read();

      if (refused != null && (tokens == null || tokens.refreshToken == refused)) throw _RefreshRefused(refused);

      /// No session left to renew: it ended while this request was out, or there never was one.
      if (tokens == null || tokens.refreshToken.isEmpty) {
        if (_endsSession(req)) await _expire();
        return handler.next(err);
      }

      final AuthTokens renewed;
      if (req.extra[_kSentAccessToken] == tokens.accessToken) {
        renewed = await _refreshSingleFlight(tokens);
      } else if (_wasRenewed(req, tokens)) {
        renewed = tokens;
      } else {
        /// Sent under a session that has been replaced since — another account, or a fresh sign-in.
        /// Retrying it would send it as someone else, and its 401 says nothing about this session.
        return handler.next(err);
      }

      await _retry(req, renewed, handler);
    } on _RefreshRefused {
      await _endSession(req);
      _debugLog('[AUTH] ${_describeRequest(req)} went out before the session ended: its 401 is passed on, not retried');
      handler.next(err);
    } catch (_) {
      /// The refresh got no answer: this request fails, and the session stays.
      handler.next(err);
    }
  }

  /// Whether [current] is what the last refresh renewed the token [req] went out with into.
  bool _wasRenewed(RequestOptions req, AuthTokens current) {
    final renewal = _lastRenewal;
    if (renewal == null) return false;

    return req.extra[_kSentAccessToken] == renewal.replaced && current.accessToken == renewal.renewed.accessToken;
  }

  Future<void> _retry(RequestOptions req, AuthTokens tokens, ErrorInterceptorHandler handler) async {
    final retry = _clone(req);
    retry.extra[_kRetried] = true;

    /// The retry carries the renewed token, so this interceptor must stay out of its way: its own
    /// 401 is answered below, once, rather than walking the refresh path again.
    retry.extra[_kSkipAuth] = true;
    retry.headers["Authorization"] = "Bearer ${tokens.accessToken}";

    try {
      final response = await mainDio.fetch(retry);
      handler.resolve(response);
    } on DioException catch (retryError) {
      /// Refused even with a renewed token, so the session is no good. Any other failure is the
      /// request's own — a validation error, a timeout — and is passed on as it is.
      if (_isRefusedAccessToken(retryError) && _endsSession(req)) await _expire();
      handler.next(retryError);
    }
  }

  /// The `error.code`s of a 401 about the token itself. Any other 401 is about something else and
  /// is passed on untouched.
  static const _tokenErrorCodes = {'UNAUTHORIZED', 'INVALID_TOKEN'};

  /// A 401 about the access token itself, as opposed to one about something else.
  static bool _isRefusedAccessToken(DioException err) {
    if (err.response?.statusCode != 401) return false;

    final data = err.response?.data;
    return data is Map && data['error'] is Map && _tokenErrorCodes.contains(data['error']['code']?.toString());
  }

  /// Ends the refused session, once for all the requests that ran into the refusal.
  Future<void> _endSession(RequestOptions req) {
    if (!_endsSession(req)) return Future<void>.value();

    final ending = _sessionEnding;
    if (ending != null) return ending;

    _debugLog('[AUTH][SESSION] Ending the refused session and opening sign-in — once, for every request that hit it');
    return _sessionEnding = _expire();
  }

  /// Clearing tokens and redirecting is [onSessionExpired]'s job — see `SessionExpiryHandler`,
  /// which collapses every call into one redirect. A failure there must not leave a request
  /// hanging, so it is logged rather than thrown.
  Future<void> _expire() async {
    try {
      await onSessionExpired();
    } catch (e, stack) {
      _debugLog('[AUTH][EXPIRE][ERR]\nerror: $e', stack: stack);
    }
  }

  static void _debugLog(String message, {StackTrace? stack}) {
    if (!EnvironmentConfig.isProd) log(message, stackTrace: stack);
  }

  static String _describeRequest(RequestOptions o) => '${o.method} ${o.path}';

  /// When a token says it was issued and when it expires, against this device's clock. The token
  /// itself is a secret and is never logged.
  static String _describeToken(String jwt) {
    try {
      final parts = jwt.split('.');
      if (parts.length != 3) return 'not a JWT';

      final claims = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1])))) as Map;
      final issued = _utcFromSeconds(claims['iat']);
      final expires = _utcFromSeconds(claims['exp']);
      if (expires == null) return 'no expiry claim';

      final left = expires.difference(DateTime.now().toUtc());
      final status = left.isNegative ? 'expired ${_describeSpan(-left)} ago' : '${_describeSpan(left)} left';

      return 'issued ${_describeUtc(issued)}, expires ${_describeUtc(expires)} '
          '($status by this device\'s clock)';
    } catch (_) {
      return 'claims unreadable';
    }
  }

  static DateTime? _utcFromSeconds(Object? seconds) =>
      seconds is num ? DateTime.fromMillisecondsSinceEpoch(seconds.toInt() * 1000, isUtc: true) : null;

  static String _describeUtc(DateTime? time) => time == null ? '?' : '${time.toIso8601String().substring(0, 19)}Z';

  static String _describeSpan(Duration d) {
    if (d.inHours > 0) return '${d.inHours}h ${d.inMinutes % 60}m';
    if (d.inMinutes > 0) return '${d.inMinutes}m ${d.inSeconds % 60}s';
    return '${d.inSeconds}s';
  }

  /// What the server said to a refresh, for the log: its status and `error.code` and message.
  static String _describeRefreshError(Object error) {
    if (error is! DioException) return 'error: $error';

    final status = error.response?.statusCode;
    if (status == null) return 'no answer (${error.type.name})';

    final data = error.response?.data;
    final body = data is Map ? data['error'] : null;
    final code = body is Map ? body['code'] : null;
    final message = body is Map ? body['message'] : (data is Map ? data['message'] : null);

    return [status, ?code, if (message != null) '"$message"'].join(' ');
  }

  /// What a request gets when its session ended before it could go out. It never reached the
  /// server, so it reads as cancelled, with the message a 401 without one of its own carries.
  static DioException _notSent(RequestOptions options) => CustomDioException(
    requestOptions: options,
    type: DioExceptionType.cancel,
    error: 'The session ended before the request was sent',
    message: 'dioUnauthorized',
  );

  /// Waits out a refresh already in flight, whatever its outcome. Returns the refresh token it was
  /// refused, when it was.
  Future<String?> _settleRefresh() async {
    final inFlight = _refreshFuture;
    if (inFlight == null) return null;

    try {
      await inFlight;
      return null;
    } on _RefreshRefused catch (e) {
      return e.refreshToken;
    } catch (_) {
      return null;
    }
  }

  Future<AuthTokens> _refreshSingleFlight(AuthTokens tokens) {
    if (tokens.refreshToken == _refusedRefreshToken) {
      return Future<AuthTokens>.error(_RefreshRefused(tokens.refreshToken));
    }

    final inFlight = _refreshFuture;
    if (inFlight != null) {
      _debugLog('[AUTH][REFRESH] Reusing in-flight refresh request');

      return inFlight;
    }

    late final Future<AuthTokens> refresh;

    refresh = _refresh(tokens).whenComplete(() {
      _debugLog('[AUTH][REFRESH] Releasing refresh lock');

      /// Only release the lock this call took — a refresh started in the
      /// meantime owns it now.
      if (identical(_refreshFuture, refresh)) _refreshFuture = null;
    });

    _refreshFuture = refresh;

    return refresh;
  }

  Future<AuthTokens> _refresh(AuthTokens from) async {
    final refreshToken = from.refreshToken;

    _debugLog(
      '[AUTH][REFRESH][REQ]\n'
      'refresh token: ${_describeToken(refreshToken)}',
    );

    final AuthTokens tokens;
    try {
      tokens = await authApi.refresh(refreshToken);
    } catch (e, stack) {
      if (!_isRefusal(e)) {
        _debugLog(
          '[AUTH][REFRESH][ERR] ${_describeRefreshError(e)}\n'
          'The session stays; the requests waiting on the refresh fail on their own.',
          stack: e is DioException ? null : stack,
        );
        rethrow;
      }

      _debugLog(
        '[AUTH][REFRESH][REFUSED] ${_describeRefreshError(e)}\n'
        'The server no longer accepts this session. Requests already sent with its access token '
        'come back 401 and are failed, not retried; none is sent after this.',
      );

      _refusedRefreshToken = refreshToken;
      _endedByRefusal = true;
      _sessionEnding = null;
      throw _RefreshRefused(refreshToken);
    }

    _debugLog(
      '[AUTH][REFRESH][RES]\n'
      'access token: ${_describeToken(tokens.accessToken)}',
    );

    /// The session may have changed while the refresh was on the wire —
    /// logged out, or switched to another saved account. These tokens
    /// then belong to a session that is gone, and saving them would put
    /// it back over whatever replaced it, so they are saved only over
    /// the session they were refreshed from. The requests waiting on
    /// them still get them: they were made for that session.
    final current = await tokenStore.read();
    if (current?.refreshToken == refreshToken) {
      await tokenStore.save(tokens);
      _lastRenewal = (replaced: from.accessToken, renewed: tokens);

      _debugLog('[AUTH][REFRESH] Tokens saved');
    } else {
      _debugLog('[AUTH][REFRESH] Session changed during the refresh; tokens not saved');
    }

    return tokens;
  }

  /// Whether the server answered the refresh and said no, as opposed to never answering it or
  /// failing on it. Only a refusal ends the session.
  ///
  /// The backend refuses an expired or revoked refresh token with a 401 and `error.code`
  /// `INVALID_TOKEN`. The rule is wider, and the one the account switcher applies to a saved
  /// account's refresh: a success status carrying `success: false`, or any client error other than
  /// a timeout or a rate limit — each of which ended the session before as well.
  static bool _isRefusal(Object error) {
    if (error is! DioException) return false;

    final status = error.response?.statusCode;
    if (status == null) return false;
    if (status >= 200 && status < 300) return true;

    return status >= 400 && status < 500 && status != 408 && status != 429;
  }

  RequestOptions _clone(RequestOptions r) {
    final o = RequestOptions(
      path: r.path,
      method: r.method,
      baseUrl: r.baseUrl,
      queryParameters: Map<String, dynamic>.from(r.queryParameters),
      data: r.data,
      headers: Map<String, dynamic>.from(r.headers),
      extra: Map<String, dynamic>.from(r.extra),
      contentType: r.contentType,
      responseType: r.responseType,
      receiveTimeout: r.receiveTimeout,
      sendTimeout: r.sendTimeout,
      connectTimeout: r.connectTimeout,
      followRedirects: r.followRedirects,
      receiveDataWhenStatusError: r.receiveDataWhenStatusError,
      validateStatus: r.validateStatus,
    );

    o.cancelToken = r.cancelToken;

    return o;
  }
}

/// The server refused [refreshToken]: its session is over.
class _RefreshRefused implements Exception {
  const _RefreshRefused(this.refreshToken);

  final String refreshToken;
}
