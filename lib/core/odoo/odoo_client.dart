import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/core/network/environment.dart';
import 'package:gbserp/core/network/network_status.dart';
import 'package:gbserp/core/offline/cache/cache_store.dart';
import 'package:gbserp/env.dart';

/// Odoo 19's External JSON-2 API: `POST /json/2/<model>/<method>` with a JSON body of the method's
/// named arguments (plus `ids` for record methods and `context`), authorised by an API key sent as
/// `Authorization: bearer <key>`. See
/// https://www.odoo.com/documentation/19.0/developer/reference/external_api.html
///
/// The key and database come from build-time defines, never from the code:
///
/// ```
/// flutter run --dart-define=ODOO_API_KEY=<key> --dart-define=ODOO_DB=<database>
/// ```
///
/// (or `--dart-define-from-file=odoo.json`, with odoo.json kept out of git).
///
/// **Offline:** every read (`search_read`, `read`, `fields_get`…) is saved on the phone. When the
/// phone is offline, or the server can't be reached, the same read is answered from what was
/// saved, so lists, details, the order form's choices and the dashboard still open.
class OdooClient {
  OdooClient({
    Dio? dio,
    String? baseUrl,
    String? apiKey,
    String? database,
    CacheStore? cache,
    NetworkStatus? networkStatus,
  }) : _apiKey = apiKey ?? Env.odooApiKey,
       _cache = cache,
       _network = networkStatus,
      _database = database ?? Env.odooDb,
      _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: baseUrl ?? (Env.odooUrl.isNotEmpty ? Env.odooUrl : EnvironmentConfig.baseUrl),
              connectTimeout: const Duration(seconds: 20),
              receiveTimeout: const Duration(seconds: 40),
              sendTimeout: const Duration(seconds: 20),
              // Odoo answers errors with a JSON body worth reading; don't throw on them.
              validateStatus: (_) => true,
            ),
          );

  final Dio _dio;
  final String _apiKey;
  final String _database;
  final CacheStore? _cache;
  final NetworkStatus? _network;

  /// The methods that only read: their answers are kept for offline.
  static const _reads = {
    'search_read',
    'read',
    'fields_get',
    'search_count',
    'name_search',
    'get_views',
    'default_get',
    'has_group',
    'onchange',
  };

  /// Whether [error] means the server was never reached (offline, timeout) — the moment to keep a
  /// change on the phone instead.
  static bool isUnreachable(Object error) => error is OdooException && error.transportToken != null;

  /// Whether a key was given at build time; without one the app runs on sample data.
  bool get isConfigured => _apiKey.isNotEmpty;

  /// Calls [method] on [model]. [ids] for record methods (`read`, `write`, `action_cancel`…),
  /// [params] for its named arguments (`domain`, `fields`, `vals_list`…). Returns the decoded
  /// result; throws an [OdooException] when Odoo refuses or the call cannot be made.
  Future<dynamic> call(
    String model,
    String method, {
    List<int>? ids,
    Map<String, dynamic> params = const {},
    Map<String, dynamic>? context,
  }) async {
    if (_apiKey.isEmpty) {
      throw const OdooException(
        status: 0,
        message: 'Odoo is not configured. Run the app with --dart-define-from-file=odoo.json',
      );
    }
    final cacheKey = _cache != null && _reads.contains(method)
        ? 'odoo:$_database:$model.$method:${jsonEncode({'ids': ids, ...params})}'
        : null;

    // Offline: answer a read from the phone straight away instead of waiting out a timeout.
    if (cacheKey != null && _network != null && !await _network.isOnline()) {
      return _fromCache(cacheKey, const OdooException(status: 0, transportToken: 'errorOnConnectivity'));
    }

    final Response<dynamic> response;
    try {
      response = await _dio.post<dynamic>(
        '/json/2/$model/$method',
        data: {
          'ids': ?ids,
          'context': {'lang': 'en_US', ...?context},
          ...params,
        },
        options: Options(
          headers: {
            'Authorization': 'bearer $_apiKey',
            if (_database.isNotEmpty) 'X-Odoo-Database': _database,
            'Content-Type': 'application/json; charset=utf-8',
            'User-Agent': 'GBSERP-mobile',
          },
        ),
      );
    } on DioException catch (e) {
      final error = OdooException.transport(e);
      if (cacheKey != null) return _fromCache(cacheKey, error);
      throw error;
    }

    final status = response.statusCode ?? 0;
    if (status >= 200 && status < 300) {
      if (cacheKey != null) unawaited(_cache!.write(cacheKey, response.data).catchError((_) {}));
      return response.data;
    }

    final body = response.data;
    final message = body is Map ? (body['message'] ?? body['name'] ?? '').toString() : '';
    developer.log('Odoo $model.$method → $status $message', name: 'odoo');
    throw OdooException(status: status, name: body is Map ? '${body['name'] ?? ''}' : '', message: message);
  }

  /// Downloads a file from an Odoo web route (e.g. a portal PDF link from `get_portal_url`), as
  /// bytes. The database is named on the request; redirects are followed by hand so the session
  /// cookie Odoo sets on the way is sent back. Throws an [OdooException] when the answer is not a
  /// file of [contentType] (an error or a login page).
  Future<List<int>> download(String path, {String contentType = 'application/pdf'}) async {
    var url = path;
    if (_database.isNotEmpty && !url.contains('db=')) url += '${url.contains('?') ? '&' : '?'}db=$_database';
    final cookies = <String, String>{};
    for (var hop = 0; hop < 6; hop++) {
      final Response<List<int>> response;
      try {
        response = await _dio.get<List<int>>(
          url,
          options: Options(
            responseType: ResponseType.bytes,
            followRedirects: false,
            headers: {
              if (_database.isNotEmpty) 'X-Odoo-Database': _database,
              if (cookies.isNotEmpty) 'Cookie': cookies.entries.map((c) => '${c.key}=${c.value}').join('; '),
              'User-Agent': 'GBSERP-mobile',
            },
          ),
        );
      } on DioException catch (e) {
        throw OdooException.transport(e);
      }
      for (final header in response.headers['set-cookie'] ?? const <String>[]) {
        final pair = header.split(';').first.split('=');
        if (pair.length >= 2) cookies[pair.first.trim()] = pair.sublist(1).join('=').trim();
      }
      final status = response.statusCode ?? 0;
      final location = response.headers.value('location');
      if (status >= 300 && status < 400 && location != null) {
        url = location;
        continue;
      }
      final type = response.headers.value('content-type') ?? '';
      if (status == 200 && type.contains(contentType)) return response.data ?? const [];
      developer.log('Odoo download $path → $status $type', name: 'odoo');
      throw OdooException(status: status == 200 ? 422 : status, message: 'Odoo did not send the file ($status)');
    }
    throw const OdooException(status: 508, message: 'Too many redirects');
  }

  /// The saved answer for [key]; else [error] (offline with nothing saved yet).
  Future<dynamic> _fromCache(String key, OdooException error) async {
    final saved = await _cache?.read(key);
    if (saved != null) return saved.data;
    throw error.transportToken == 'errorOnConnectivity'
        ? const OdooException(status: 0, transportToken: 'errorOfflineNoData')
        : error;
  }

  // --- Shorthands ---------------------------------------------------------------------------

  Future<List<Map<String, dynamic>>> searchRead(
    String model, {
    List<dynamic> domain = const [],
    List<String> fields = const [],
    int? limit,
    int? offset,
    String? order,
  }) async {
    final result = await call(
      model,
      'search_read',
      params: {'domain': domain, 'fields': fields, 'limit': ?limit, 'offset': ?offset, 'order': ?order},
    );
    return [for (final row in result as List) Map<String, dynamic>.from(row as Map)];
  }

  Future<List<Map<String, dynamic>>> read(String model, List<int> ids, {List<String> fields = const []}) async {
    final result = await call(model, 'read', ids: ids, params: {'fields': fields});
    return [for (final row in result as List) Map<String, dynamic>.from(row as Map)];
  }

  /// Models whose `create` takes one record (`vals`) rather than a list (`vals_list`): a custom
  /// module that overrides `create(self, vals)` changes the argument's name.
  final Set<String> _singleCreate = {};

  /// Creates one record; returns its id.
  Future<int> create(String model, Map<String, dynamic> values) async {
    Future<dynamic> asSingle() => call(model, 'create', params: {'vals': values});
    dynamic result;
    if (_singleCreate.contains(model)) {
      result = await asSingle();
    } else {
      try {
        result = await call(model, 'create', params: {
          'vals_list': [values],
        });
      } on OdooException catch (e) {
        // "missing a required argument: 'vals'" / "unexpected keyword argument 'vals_list'".
        final m = e.message;
        if (!(m.contains("'vals'") || m.contains('vals_list') || m.contains('argument: vals'))) rethrow;
        _singleCreate.add(model);
        result = await asSingle();
      }
    }
    return switch (result) {
      [final int id, ...] => id,
      final int id => id,
      _ => throw OdooException(status: 0, message: 'Odoo did not return the new $model id ($result)'),
    };
  }

  /// The model's fields: technical name → its description (`string`, `type`, `relation`,
  /// `selection`, `required`, `readonly`).
  Future<Map<String, Map<String, dynamic>>> fieldsGet(String model) async {
    final result = await call(model, 'fields_get', params: {
      'attributes': ['string', 'type', 'relation', 'selection', 'required', 'readonly'],
    });
    return {
      for (final entry in (result as Map).entries) entry.key as String: Map<String, dynamic>.from(entry.value as Map),
    };
  }
}

/// Odoo refused a call, or it could not be made.
class OdooException implements Exception {
  final int status;
  final String name;
  final String message;

  /// The transport token (`errorOnConnectivity`…) when the server was never reached.
  final String? transportToken;

  const OdooException({required this.status, this.name = '', this.message = '', this.transportToken});

  factory OdooException.transport(DioException e) => OdooException(
    status: e.response?.statusCode ?? 0,
    message: e.message ?? '',
    transportToken: switch (e.type) {
      DioExceptionType.connectionTimeout => 'errorOnConnectionTimeout',
      DioExceptionType.sendTimeout => 'errorOnSendTimeout',
      DioExceptionType.receiveTimeout => 'errorOnReceiveTimeout',
      _ => 'errorOnConnectivity',
    },
  );

  /// As the app's [Failure]: no connection → [NetworkFailure]; a bad key → session ended; Odoo's own
  /// message (an access error, a validation error) as it is.
  Failure toFailure() => switch (this) {
    OdooException(:final transportToken?) => NetworkFailure(transportToken),
    OdooException(status: 401) => ServerFailure(message.isEmpty ? 'dioUnauthorized' : 'Odoo: $message'),
    OdooException(status: 403) when message.isEmpty => const ServerFailure('dioForbidden'),
    OdooException(status: 404) when message.isEmpty => const ServerFailure('dioNotFound'),
    _ when message.isNotEmpty => ServerFailure(message),
    _ => const ServerFailure('dioInternalServerError'),
  };

  @override
  String toString() => 'OdooException($status $name: $message)';
}
