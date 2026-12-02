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

  // @generator:routes (tool/new_feature.dart adds new routes above this line)
}
