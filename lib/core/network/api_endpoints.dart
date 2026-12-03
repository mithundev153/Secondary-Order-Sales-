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

  /// Dashboard
  /// TODO: the real dashboard summary path. Any flat JSON of numbers in `data` is shown as figures.
  static const dashboardSummary = '/api/v1/dashboard/summary';

  /// Leave
  static const leaveApply = '/api/v1/leave/apply';
  static const leaveRequests = '/api/v1/leave/requests';

  /// TODO: the real leave-types path (a list of `{id, name}`); until then the form asks for the id.
  static const leaveTypes = '/api/v1/leave/types';

  // @generator:endpoints (tool/new_feature.dart adds new endpoints above this line)
}
