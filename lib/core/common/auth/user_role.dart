import 'package:secondary_sales/core/routes/app_routes.dart';

/// The roles the app serves, and where each one lands after authentication.
///
/// The API sends the role as a free-form string, so [fromWire] is the single
/// place that string is interpreted. An unknown or missing value falls back to
/// [UserRole.salesOfficer], which preserves the previous `default:` behaviour.
///
/// Note the wire value for [zonalManager] is `zonal_manager`, while the feature
/// folder is `roles/higher_authority/zm/`.
enum UserRole {
  salesOfficer('sales_officer'),
  distributor('distributor'),
  salesManager('sales_manager'),
  zonalManager('zonal_manager'),
  regionalManager('regional_sales_manager'),
  deliveryPerson('delivery_person')
  ;

  const UserRole(this.wireValue);

  /// The value the API uses for this role.
  final String wireValue;

  /// Maps an API role string onto a [UserRole], defaulting to
  /// [UserRole.salesOfficer] for null, empty, or unrecognised values.
  static UserRole fromWire(String? value) {
    for (final role in UserRole.values) {
      if (role.wireValue == value) return role;
    }
    return UserRole.salesOfficer;
  }

  /// The route this role lands on once signed in. Every role shares the one dashboard for now;
  /// give a role its own route here once it has its own home.
  String get homeRoute => AppRoutes.dashboard;
}
