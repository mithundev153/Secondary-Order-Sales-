import 'package:dio/dio.dart';
import 'package:gbserp/core/common/auth/auth_api.dart';
import 'package:gbserp/core/common/auth/auth_tokens.dart';
import 'package:gbserp/core/network/device_header_interceptor.dart';
import 'package:gbserp/core/network/error_interceptor.dart';
import 'package:gbserp/core/network/redacted_log_interceptor.dart';
import 'package:gbserp/core/network/request_interceptor.dart';
import 'package:gbserp/core/network/retry_interceptor.dart';

class ApiClient {
  final Dio dio;

  late final RequestInterceptor _auth;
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
