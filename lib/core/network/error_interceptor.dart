import 'package:dio/dio.dart';

/// Maps transport failures onto readable messages.
///
/// It deliberately does not touch 401s: refresh-then-expire is owned by
/// `RequestInterceptor`, which runs earlier in the chain and redirects through
/// `SessionExpiryHandler`. A second redirect path here is what made the sign-in
/// page appear several times over.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(_mapException(err));
  }

  /// The `_` case keeps this compiling when a newer dio adds a [DioExceptionType] value.
  DioException _mapException(DioException err) => switch (err.type) {
    DioExceptionType.connectionError => _build(err, "errorOnConnectivity"),
    DioExceptionType.connectionTimeout => _build(err, "errorOnConnectionTimeout"),
    DioExceptionType.sendTimeout => _build(err, "errorOnSendTimeout"),
    DioExceptionType.receiveTimeout => _build(err, "errorOnReceiveTimeout"),
    DioExceptionType.cancel => _build(err, "dioCancel"),
    DioExceptionType.badCertificate => _build(err, "dioBadCertificate"),
    DioExceptionType.badResponse => _handleBadResponse(err),
    _ => _build(err, "dioUnKnown"),
  };

  DioException _handleBadResponse(DioException err) {
    final response = err.response;
    final data = response?.data;
    String? serverMessage;

    if (data is Map<String, dynamic>) {
      if (data.containsKey('error') && data['error'] is Map) {
        serverMessage = data['error']['message']?.toString();
      } else if (data.containsKey('message')) {
        serverMessage = data['message']?.toString();
      }
    }

    if (serverMessage != null && serverMessage.isNotEmpty) {
      return _build(err, serverMessage);
    }

    final code = response?.statusCode ?? 0;
    const messages = {
      400: "dioBadRequest",
      401: "dioUnauthorized",
      403: "dioForbidden",
      404: "dioNotFound",
      409: "dioConflict",
      429: "dioTooManyRequests",
      500: "dioInternalServerError",
      502: "dioBadGateway",
      503: "dioServiceUnavailable",
      504: "dioGatewayTimeout",
    };

    return _build(err, messages[code] ?? "dioInvalidStatusCode");
  }

  DioException _build(DioException err, String message) {
    return CustomDioException(
      requestOptions: err.requestOptions,
      response: err.response,
      type: err.type,
      error: err.error,
      message: message,
    );
  }
}

class CustomDioException extends DioException {
  CustomDioException({required super.requestOptions, super.response, super.type, super.error, super.message});

  @override
  String toString() {
    if (message != null && message!.isNotEmpty) {
      return message!;
    }
    return super.toString();
  }
}
