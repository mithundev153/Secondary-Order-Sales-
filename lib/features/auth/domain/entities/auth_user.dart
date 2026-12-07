import 'package:equatable/equatable.dart';
import 'package:secondary_sales/core/common/auth/user_role.dart';

/// Who is signed in, as the login API describes them.
class AuthUser extends Equatable {
  final int id;
  final String name;

  /// What they signed in with: an email or a username.
  final String login;

  /// The role as the API sends it, e.g. `zonal_manager`; see [userRole].
  final String role;

  /// The role's display name from the API, e.g. "Zonal Manager".
  final String roleName;
  final String phone;

  /// What the account may do, e.g. `order.create`; see [can].
  final List<String> permissions;

  const AuthUser({
    required this.id,
    required this.name,
    required this.login,
    required this.role,
    this.roleName = '',
    this.phone = '',
    this.permissions = const [],
  });

  UserRole get userRole => UserRole.fromWire(role);

  /// The API's role name, or "zonal_manager" → "Zonal Manager" when it sent none.
  String get roleLabel => roleName.isNotEmpty
      ? roleName
      : role
            .split('_')
            .where((part) => part.isNotEmpty)
            .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
            .join(' ');

  /// Whether the account has [permission], e.g. `can('order.create')`.
  bool can(String permission) => permissions.contains(permission);

  @override
  List<Object?> get props => [id, name, login, role, roleName, phone, permissions];
}
