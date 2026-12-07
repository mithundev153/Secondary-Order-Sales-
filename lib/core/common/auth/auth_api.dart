import 'package:dio/dio.dart';
import 'package:secondary_sales/core/common/auth/auth_tokens.dart';
import 'package:secondary_sales/core/common/models/api_response.dart';
import 'package:secondary_sales/core/network/api_endpoints.dart';

class AuthApi {
  final Dio refreshDio;

  AuthApi(this.refreshDio);

  Future<AuthTokens> refresh(String refreshToken) async {
    final res = await refreshDio.post(
      ApiEndpoints.refreshToken,
      data: {'refresh_token': refreshToken},
      options: Options(headers: {'Authorization': null}),
    );

    final apiResponse = ApiResponse<Map<String, dynamic>>.fromJson(
      res.data,
      (json) => json as Map<String, dynamic>,
    );

    if (apiResponse.success && apiResponse.data != null) {
      final data = apiResponse.data!;
      return AuthTokens(
        accessToken: data['access_token'] as String,
        refreshToken: (data['refresh_token'] as String?) ?? refreshToken,
        accessExpiry: DateTime.now().add(Duration(seconds: (data['expires_in'] as num).toInt())),
      );
    } else {
      throw DioException(
        requestOptions: res.requestOptions,
        response: res,
        message: apiResponse.error?.message ?? 'Token Refresh Failed',
      );
    }
  }
}
