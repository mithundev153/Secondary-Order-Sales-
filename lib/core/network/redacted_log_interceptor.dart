import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';

import 'package:secondary_sales/core/network/environment.dart';

class RedactedLogInterceptor extends Interceptor {
  RedactedLogInterceptor({
    this.logRequestBody = true,
    this.logResponseBody = true,
    this.enableRedaction = true,
  });

  final bool logRequestBody;
  final bool logResponseBody;
  final bool enableRedaction;

  static const _redactHeaders = {
    'authorization',
    'cookie',
    'set-cookie',
    'x-api-key',
    'idempotency-key',
  };

  static const _redactKeys = {
    // 'password',
    // 'pass',
    // 'pin',
    // 'otp',
    // 'code',
    // 'token',
    // 'access_token',
    // 'refresh_token',
    // 'secret',
    // 'client_secret',
    // 'card',
    // 'card_number',
    // 'cvv',
    // 'cvc',
    // 'pan',
    // 'account',
    // 'account_number',
    // 'iban',
    'base64',
  };

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    if (EnvironmentConfig.isProd) {
      return handler.next(options);
    }

    final data = options.data;

    final headers = enableRedaction ? _sanitizeHeaders(options.headers) : Map<String, dynamic>.from(options.headers);

    // Dio replaces the content type for a multipart body in `_dispatchRequest`,
    // which runs after every request interceptor — so whatever the header map
    // holds here is stale. Log what will actually be sent.
    if (data is FormData) {
      headers[Headers.contentTypeHeader] = '${Headers.multipartFormDataContentType}; boundary=${data.boundary}';
    }

    final query = enableRedaction ? _sanitizeAny(options.queryParameters) : options.queryParameters;

    final sb = StringBuffer()
      ..writeln('[REQ] ${options.method} ${options.uri}')
      ..writeln('headers: ${_pretty(headers)}')
      ..writeln('query: ${_pretty(query)}');

    if (logRequestBody) {
      final raw = data is FormData ? _formDataToMap(data) : data;

      final body = enableRedaction ? _sanitizeAny(raw) : raw;

      sb.writeln('body: ${_pretty(body)}');
    }

    log(sb.toString());

    handler.next(options);
  }

  @override
  void onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    if (EnvironmentConfig.isProd) {
      return handler.next(response);
    }

    final options = response.requestOptions;

    final headers = enableRedaction ? _sanitizeHeaders(options.headers) : Map<String, dynamic>.from(options.headers);

    final sb = StringBuffer()
      ..writeln(
        '[RES] ${response.statusCode} ${options.method} ${options.uri}',
      )
      ..writeln('headers: ${_pretty(headers)}');

    if (logResponseBody) {
      final data = enableRedaction ? _sanitizeAny(response.data) : response.data;

      sb.writeln('data: ${_pretty(data)}');
    }

    log(sb.toString());

    handler.next(response);
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) {
    if (!EnvironmentConfig.isProd) {
      final options = err.requestOptions;

      final headers = enableRedaction ? _sanitizeHeaders(options.headers) : Map<String, dynamic>.from(options.headers);

      final sb = StringBuffer()
        ..writeln('[ERR] ${options.method} ${options.uri}')
        ..writeln('headers: ${_pretty(headers)}')
        ..writeln('status: ${err.response?.statusCode}')
        ..writeln('type: ${err.type}')
        ..writeln('message: ${err.message}');

      if (logResponseBody && err.response?.data != null) {
        final errorData = enableRedaction ? _sanitizeAny(err.response?.data) : err.response?.data;

        sb.writeln('error_data: ${_pretty(errorData)}');
      }

      log(sb.toString());
    }

    handler.next(err);
  }

  /// `FormData` has no readable `toString()`, so render it as the parts it will
  /// be sent as: text fields by name, and each file as a short descriptor.
  /// Field values are left as-is here — [_sanitizeAny] redacts and decodes them
  /// afterwards, the same as it would for a plain JSON body.
  Map<String, dynamic> _formDataToMap(FormData formData) {
    final parts = <String, List<dynamic>>{};

    void add(String key, dynamic value) => parts.putIfAbsent(key, () => []).add(value);

    for (final field in formData.fields) {
      add(field.key, field.value);
    }

    for (final file in formData.files) {
      final media = file.value.contentType;

      add(
        file.key,
        '<file ${file.value.filename ?? 'unnamed'}'
        '${media != null ? ', $media' : ''}'
        ', ${file.value.length} bytes>',
      );
    }

    // A repeated part name is legal in multipart, so keep every value rather
    // than letting the last one win.
    return parts.map((key, values) => MapEntry(key, values.length == 1 ? values.first : values));
  }

  Map<String, dynamic> _sanitizeHeaders(
    Map<String, dynamic> headers,
  ) {
    final out = <String, dynamic>{};

    headers.forEach((key, value) {
      final lowerKey = key.toLowerCase();

      final shouldRedact = _redactHeaders.any(
        (e) => lowerKey.contains(e),
      );

      out[key] = shouldRedact ? '***' : value;
    });

    return out;
  }

  dynamic _sanitizeAny(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is Map) {
      final out = <String, dynamic>{};

      value.forEach((key, val) {
        final lowerKey = key.toString().toLowerCase();

        final shouldRedact = _redactKeys.any(
          (e) => lowerKey.contains(e),
        );

        out[key.toString()] = shouldRedact ? '***' : _sanitizeAny(val);
      });

      return out;
    }

    if (value is List) {
      return value.map(_sanitizeAny).toList();
    }

    if (value is String) {
      final trimmed = value.trim();

      final isJson =
          (trimmed.startsWith('{') && trimmed.endsWith('}')) || (trimmed.startsWith('[') && trimmed.endsWith(']'));

      if (isJson) {
        try {
          final decoded = jsonDecode(value);

          return _sanitizeAny(decoded);
        } catch (_) {}
      }
    }

    return value;
  }

  String _pretty(dynamic data) {
    try {
      return const JsonEncoder.withIndent('  ').convert(data);
    } catch (_) {
      return data.toString();
    }
  }
}
