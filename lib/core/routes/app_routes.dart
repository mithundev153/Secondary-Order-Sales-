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

  /// Sales order: customer → order form (arguments: the Customer) → review (pushed with the form's
  /// cubit) → confirmed (arguments: the SalesOrder); my orders; one order (arguments: its id).
  static const String salesCustomers = '/salesCustomers';
  static const String salesOrderForm = '/salesOrderForm';
  static const String salesOrderReview = '/salesOrderReview';
  static const String salesOrderConfirm = '/salesOrderConfirm';
  static const String salesOrders = '/salesOrders';
  static const String salesOrderDetail = '/salesOrderDetail';

  // @generator:routes (tool/new_feature.dart adds new routes above this line)
}
