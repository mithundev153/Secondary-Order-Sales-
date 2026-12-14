import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/core/network/environment.dart';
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
class OdooClient {
  OdooClient({Dio? dio, String? baseUrl, String? apiKey, String? database})
    : _apiKey = apiKey ?? Env.odooApiKey,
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
      throw OdooException.transport(e);
    }

    final status = response.statusCode ?? 0;
    if (status >= 200 && status < 300) return response.data;

    final body = response.data;
    final message = body is Map ? (body['message'] ?? body['name'] ?? '').toString() : '';
    developer.log('Odoo $model.$method → $status $message', name: 'odoo');
    throw OdooException(status: status, name: body is Map ? '${body['name'] ?? ''}' : '', message: message);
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

  /// Creates one record; returns its id.
  Future<int> create(String model, Map<String, dynamic> values) async {
    final result = await call(model, 'create', params: {
      'vals_list': [values],
    });
    return result is List ? result.first as int : result as int;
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
