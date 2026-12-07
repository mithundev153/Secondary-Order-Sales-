import 'package:secondary_sales/core/base/base_remote_data_source.dart';
import 'package:secondary_sales/core/error/exceptions.dart';
import 'package:secondary_sales/core/network/api_client.dart';
import 'package:secondary_sales/core/network/api_endpoints.dart';
import 'package:secondary_sales/core/utils/json_parser.dart';
import 'package:secondary_sales/features/auth/data/models/login_response_model.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResponseModel> signIn({required String username, required String password});

  /// Tells the server the session is over. Best effort: the app signs out either way.
  Future<void> logout({required String refreshToken});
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

  @override
  Future<void> logout({required String refreshToken}) async {
    try {
      await post<void>(ApiEndpoints.logout, body: {'refresh_token': refreshToken}, parse: (_) {});
    } catch (_) {
      // Signing out never waits on the server.
    }
  }
}
