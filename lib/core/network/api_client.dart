import 'package:dio/dio.dart';
import 'package:job_play/core/common/auth/auth_api.dart';
import 'package:job_play/core/common/auth/auth_tokens.dart';
import 'package:job_play/core/network/device_header_interceptor.dart';
import 'package:job_play/core/network/error_interceptor.dart';
import 'package:job_play/core/network/redacted_log_interceptor.dart';
import 'package:job_play/core/network/request_interceptor.dart';
import 'package:job_play/core/network/retry_interceptor.dart';

class ApiClient {
  final Dio dio;

  ApiClient({
    required this.dio,
    required TokenStore tokenStore,
    required AuthApi authApi,
    required Dio mainDio,
    required Future<void> Function() onSessionExpired,
    required DeviceHeaderInterceptor deviceHeaderInterceptor,
  }) {
    dio.interceptors.addAll([
      deviceHeaderInterceptor,
      RequestInterceptor(
        tokenStore: tokenStore,
        authApi: authApi,
        mainDio: mainDio,
        onSessionExpired: onSessionExpired,
      ),
      RetryInterceptor(dio: dio),
      ErrorInterceptor(),
      RedactedLogInterceptor(enableRedaction: true),
    ]);
  }
}
