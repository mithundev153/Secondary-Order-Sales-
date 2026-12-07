import 'package:secondary_sales/core/utils/json_parser.dart';
import 'package:secondary_sales/features/auth/domain/entities/auth_user.dart';

class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.id,
    required super.name,
    required super.login,
    required super.role,
    super.roleName,
    super.phone,
    super.permissions,
  });

  /// Reads the `user` object of the login response. Keys are read loosely (`name` or
  /// `full_name`, `username` or `email`, `mobile` or `phone`) so a small backend rename doesn't
  /// break sign-in. [permissions] come from beside the user in the login response.
  factory AuthUserModel.fromJson(Map<String, dynamic> json, {List<String>? permissions}) {
    String text(List<String> keys) {
      for (final key in keys) {
        final value = JsonParser.toStringValue(json[key]);
        if (value != null && value.trim().isNotEmpty) return value.trim();
      }
      return '';
    }

    final kept = json['permissions'];

    return AuthUserModel(
      id: JsonParser.toInt(json['id']) ?? JsonParser.toInt(json['user_id']) ?? 0,
      name: text(['name', 'full_name', 'display_name']),
      login: text(['username', 'login', 'email']),
      role: text(['role', 'user_role']),
      roleName: text(['role_name']),
      phone: text(['mobile', 'phone']),
      permissions: permissions ?? (kept is List ? kept.whereType<String>().toList() : const []),
    );
  }

  factory AuthUserModel.fromEntity(AuthUser user) => AuthUserModel(
    id: user.id,
    name: user.name,
    login: user.login,
    role: user.role,
    roleName: user.roleName,
    phone: user.phone,
    permissions: user.permissions,
  );

  /// What is kept on the phone, so a restart opens the dashboard without signing in again.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'username': login,
    'role': role,
    'role_name': roleName,
    'mobile': phone,
    'permissions': permissions,
  };
}
