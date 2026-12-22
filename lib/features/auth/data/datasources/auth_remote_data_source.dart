import 'package:gbserp/core/base/base_remote_data_source.dart';
import 'package:gbserp/core/error/exceptions.dart';
import 'package:gbserp/core/network/api_client.dart';
import 'package:gbserp/core/network/api_endpoints.dart';
import 'package:gbserp/core/utils/json_parser.dart';
import 'package:gbserp/features/auth/data/models/login_response_model.dart';
import 'package:gbserp/features/auth/domain/entities/password_reset_challenge.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResponseModel> signIn({required String username, required String password});

  /// Tells the server the session is over. Best effort: the app signs out either way.
  Future<void> logout({required String refreshToken});

  /// Forgot password, step 1: the server sends a code to the account's phone or email.
  Future<PasswordResetChallenge> requestPasswordReset({required String username});

  /// Forgot password, step 2: the code and the new password.
  Future<void> resetPassword({required String challengeId, required String code, required String newPassword});

  /// Signed in: the current password and the new one.
  Future<void> changePassword({required String currentPassword, required String newPassword});
}

class AuthRemoteDataSourceImpl extends BaseRemoteDataSource implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({required ApiClient apiClient}) : super(apiClient);

  @override
  Future<LoginResponseModel> signIn({required String username, required String password}) {
    // TODO: match the field names to the login API in Swagger if they differ.
    return post(
      ApiEndpoints.signIn,
      body: {'username': username, 'password': password},
      fallbackMessage: 'Sign in failed',
      parse: (data) {
        final json = BaseRemoteDataSource.asMap(data);
        if (LoginResponseModel.hasSession(json)) return LoginResponseModel.fromJson(json);

        // Signed in, but the server wants this device verified first (a new app is a new device).
        final challengeId = JsonParser.toInt(json['challenge_id']);
        if (challengeId != null) {
          throw DeviceOtpRequiredException(
            message: 'This device needs to be verified before signing in.',
            challengeId: challengeId,
          );
        }
        throw ServerException('Sign in failed');
      },
    );
  }

  // TODO(api): match the password field names to Swagger if they differ.
  @override
  Future<PasswordResetChallenge> requestPasswordReset({required String username}) {
    return post(
      ApiEndpoints.forgotPassword,
      body: {'username': username},
      fallbackMessage: 'Could not send the code',
      parse: (data) {
        final json = BaseRemoteDataSource.asMap(data);
        final id = json['challenge_id'] ?? json['reset_token'] ?? json['token'];
        if (id == null) throw ServerException('Could not send the code');
        return PasswordResetChallenge(
          challengeId: '$id',
          sentTo: '${json['sent_to'] ?? json['destination'] ?? ''}',
          codeLength: JsonParser.toInt(json['otp_length']) ?? 6,
          resendAfter: Duration(seconds: JsonParser.toInt(json['resend_after']) ?? 60),
        );
      },
    );
  }

  @override
  Future<void> resetPassword({required String challengeId, required String code, required String newPassword}) {
    return post<void>(
      ApiEndpoints.verifyForgotPasswordOtp,
      body: {
        'challenge_id': challengeId,
        'otp': code,
        'new_password': newPassword,
        'new_password_confirmation': newPassword,
      },
      fallbackMessage: 'Could not reset the password',
      parse: (_) {},
    );
  }

  @override
  Future<void> changePassword({required String currentPassword, required String newPassword}) {
    return post<void>(
      ApiEndpoints.changePassword,
      body: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPassword,
      },
      fallbackMessage: 'Could not change the password',
      parse: (_) {},
    );
  }

  @override
  Future<void> logout({required String refreshToken}) async {
    try {
      await post<void>(ApiEndpoints.logout, body: {'refresh_token': refreshToken}, parse: (_) {});
    } catch (_) {
      // Signing out never waits on the server.
    }
  }
}
