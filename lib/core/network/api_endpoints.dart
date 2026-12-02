/// Every API path the app calls, relative to [EnvironmentConfig.baseUrl].
///
/// Add a feature's endpoints here, grouped under a comment with its name.
class ApiEndpoints {
  ApiEndpoints._();

  /// Auth
  static const signIn = '/api/v1/auth/login';
  static const registerDevice = '/api/v1/auth/verify-device';
  static const refreshToken = '/api/v1/auth/refresh-token';
  static const forgotPassword = '/api/v1/auth/forgot-password';
  static const verifyForgotPasswordOtp = '/api/v1/auth/forgot-password/verify';
  static const logout = '/api/v1/auth/logout';

  // @generator:endpoints (tool/new_feature.dart adds new endpoints above this line)
}
