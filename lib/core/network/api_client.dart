import 'package:dio/dio.dart';
import 'package:secondary_sales/core/common/auth/auth_api.dart';
import 'package:secondary_sales/core/common/auth/auth_tokens.dart';
import 'package:secondary_sales/core/network/device_header_interceptor.dart';
import 'package:secondary_sales/core/network/error_interceptor.dart';
import 'package:secondary_sales/core/network/redacted_log_interceptor.dart';
import 'package:secondary_sales/core/network/request_interceptor.dart';
import 'package:secondary_sales/core/network/retry_interceptor.dart';

class ApiClient {
  final Dio dio;

  late final RequestInterceptor _auth;

  /// The access token to sign something that is not a Dio request with (the socket handshake) —
  /// refreshed first when it is about to expire, through the same single refresh as requests.
  Future<String?> accessToken() => _auth.accessToken();

  ApiClient({
    required this.dio,
    required TokenStore tokenStore,
    required AuthApi authApi,
    required Dio mainDio,
    required Future<void> Function() onSessionExpired,
    required DeviceHeaderInterceptor deviceHeaderInterceptor,
  }) {
    _auth = RequestInterceptor(
      tokenStore: tokenStore,
      authApi: authApi,
      mainDio: mainDio,
      onSessionExpired: onSessionExpired,
    );
    dio.interceptors.addAll([
      deviceHeaderInterceptor,
      _auth,
      RetryInterceptor(dio: dio),
      ErrorInterceptor(),
      RedactedLogInterceptor(enableRedaction: true),
    ]);
  }
}
