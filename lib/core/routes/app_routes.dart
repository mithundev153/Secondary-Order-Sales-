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


  /// Sales order: customer → order form (arguments: the Customer) → review (pushed with the form's
  /// cubit) → confirmed (arguments: the SalesOrder); my orders; one order (arguments: its id).
  static const String salesOrderForm = '/salesOrderForm';
  static const String salesOrderReview = '/salesOrderReview';
  static const String salesOrderConfirm = '/salesOrderConfirm';
  static const String salesOrders = '/salesOrders';
  /// Forgot password (from sign-in; its argument is the ID typed there) and change password.
  static const String forgotPassword = '/forgotPassword';
  static const String changePassword = '/changePassword';

  /// The notifications list; its argument is the dashboard's NotificationsCubit.
  static const String notifications = '/notifications';
  static const String salesOrderDetail = '/salesOrderDetail';

  /// New-customer requests: the user's list, and the request form.
  static const String customerRequests = '/customerRequests';
  static const String customerRequestForm = '/customerRequestForm';

  /// The user's customers (with who hasn't ordered lately), and orders waiting for their approval.
  static const String myCustomers = '/myCustomers';
  static const String approvals = '/approvals';

  // @generator:routes (tool/new_feature.dart adds new routes above this line)
}
