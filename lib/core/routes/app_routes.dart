/// Route names for the app.
///
/// Every route declared here must have a matching `case` in [AppPages.generateRoute].
/// Navigation always goes through these constants.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String signIn = '/signIn';
  static const String dashboard = '/dashboard';

  /// The smart widget showcase (developers only).
  static const String uiKit = '/uiKit';

  /// The outbox: changes waiting to sync, and the ones the server turned down.
  static const String syncCenter = '/syncCenter';

  /// Leave: the application form, and my requests.
  static const String leaveApply = '/leaveApply';
  static const String leaveRequests = '/leaveRequests';

  /// Secondary order: outlet → products (arguments: the Outlet) → review (pushed with the products
  /// page's cubit) → success (arguments: the SecondaryOrder); my orders; one order (arguments: its id).
  static const String soOutlets = '/soOutlets';
  static const String soProducts = '/soProducts';
  static const String soReview = '/soReview';
  static const String soSuccess = '/soSuccess';
  static const String soOrders = '/soOrders';
  static const String soDetail = '/soDetail';

  // @generator:routes (tool/new_feature.dart adds new routes above this line)
}
