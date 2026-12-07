import 'package:secondary_sales/core/common/auth/auth_tokens.dart';
import 'package:secondary_sales/core/utils/json_parser.dart';
import 'package:secondary_sales/features/auth/data/models/auth_user_model.dart';

/// The `data` of a successful `POST /api/v1/auth/login`:
///
/// ```json
/// {
///   "user":        { "id", "username", "name", "email", "mobile", "role", "role_name", … },
///   "tokens":      { "access_token", "refresh_token", "expires_in", "token_type" },
///   "device":      { "is_registered", … },
///   "permissions": ["order.create", …],
///   "settings":    { "must_change_password", … }
/// }
/// ```
class LoginResponseModel {
  final AuthTokens tokens;
  final AuthUserModel user;

  /// The server wants a new password before the app is used.
  final bool mustChangePassword;

  const LoginResponseModel({required this.tokens, required this.user, this.mustChangePassword = false});

  /// The token fields: under `tokens`, or (older shape) on `data` itself.
  static Map<String, dynamic> _tokensOf(Map<String, dynamic> json) {
    final tokens = json['tokens'];
    return tokens is Map<String, dynamic> ? tokens : json;
  }

  /// Whether [json] carries a session at all. A login that needs something else first — a device
  /// OTP — answers without one.
  static bool hasSession(Map<String, dynamic> json) =>
      (JsonParser.toStringValue(_tokensOf(json)['access_token']) ?? '').isNotEmpty;

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    final tokens = _tokensOf(json);
    final expiresIn = JsonParser.toInt(tokens['expires_in']) ?? 1800;
    final user = json['user'];
    final permissions = json['permissions'];
    final settings = json['settings'];

    return LoginResponseModel(
      tokens: AuthTokens(
        accessToken: JsonParser.toStringValue(tokens['access_token']) ?? '',
        refreshToken: JsonParser.toStringValue(tokens['refresh_token']) ?? '',
        accessExpiry: DateTime.now().add(Duration(seconds: expiresIn)),
      ),
      user: AuthUserModel.fromJson(
        user is Map<String, dynamic> ? user : const {},
        permissions: permissions is List ? permissions.whereType<String>().toList() : const [],
      ),
      mustChangePassword: settings is Map && settings['must_change_password'] == true,
    );
  }
}
