import 'package:flutter_test/flutter_test.dart';
import 'package:secondary_sales/core/common/auth/user_role.dart';
import 'package:secondary_sales/core/routes/app_routes.dart';
import 'package:secondary_sales/features/auth/data/models/auth_user_model.dart';
import 'package:secondary_sales/features/auth/data/models/login_response_model.dart';

/// The `data` of a real `POST /api/v1/auth/login` response (tokens shortened).
const _loginData = {
  'user': {
    'id': 19,
    'username': 'mithun.zonal@gmail.com',
    'name': 'Mithun Zonal Manager',
    'email': 'mithun.zonal@gmail.com',
    'mobile': '01752834612',
    'role': 'zonal_manager',
    'role_name': 'Zonal Manager',
  },
  'tokens': {'access_token': 'access', 'refresh_token': 'refresh', 'expires_in': 1800, 'token_type': 'Bearer'},
  'device': {'is_registered': true},
  'permissions': ['order.create', 'outlet.view'],
  'settings': {'must_change_password': false},
};

void main() {
  group('LoginResponseModel', () {
    test('reads tokens from "tokens" and the user beside them', () {
      expect(LoginResponseModel.hasSession(_loginData), isTrue);

      final result = LoginResponseModel.fromJson(_loginData);
      expect(result.tokens.accessToken, 'access');
      expect(result.tokens.refreshToken, 'refresh');
      expect(result.mustChangePassword, isFalse);

      final user = result.user;
      expect(user.id, 19);
      expect(user.name, 'Mithun Zonal Manager');
      expect(user.login, 'mithun.zonal@gmail.com');
      expect(user.phone, '01752834612');
      expect(user.userRole, UserRole.zonalManager);
      expect(user.roleLabel, 'Zonal Manager');
      expect(user.can('order.create'), isTrue);
      expect(user.can('claim.view'), isFalse);
      expect(user.userRole.homeRoute, AppRoutes.dashboard);
    });

    test('still reads tokens placed directly on data', () {
      expect(LoginResponseModel.hasSession(const {'access_token': 'x'}), isTrue);
      expect(LoginResponseModel.hasSession(const {'challenge_id': 3}), isFalse);
    });
  });

  test('a kept user round-trips through what is stored on the phone', () {
    final user = LoginResponseModel.fromJson(_loginData).user;
    expect(AuthUserModel.fromJson(user.toJson()), user);
  });

  test('the role label falls back to the role when the API sends no name', () {
    final user = AuthUserModel.fromJson(const {'id': 1, 'name': 'A', 'role': 'sales_officer'});
    expect(user.roleLabel, 'Sales Officer');
  });
}
