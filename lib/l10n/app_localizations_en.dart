// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get accountOpen => 'Open your account';

  @override
  String get allFilter => 'All';

  @override
  String get appName => 'GBS Sales';

  @override
  String appVersion(Object version) {
    return 'Version $version';
  }

  @override
  String get applyFilters => 'Apply filters';

  @override
  String get batchCol => 'Batch';

  @override
  String batchValue(Object batch) {
    return 'Batch $batch';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get dashboardAccountLogin => 'Signed in as';

  @override
  String get dashboardAccountPhone => 'Phone';

  @override
  String dashboardPeriodWithDates(Object period, Object dates) {
    return '$period · $dates';
  }

  @override
  String get dashboardSectionErrorTitle => 'Couldn\'t load';

  @override
  String get dashboardSectionNotLoaded => 'This section didn\'t load';

  @override
  String get dashboardSectionOfflineTitle => 'You\'re offline';

  @override
  String get dashboardSectionTryAgain => 'Try again';

  @override
  String get dashboardStartBody => 'Add its cards to the dashboard; this one is a placeholder.';

  @override
  String get dashboardStartTitle => 'Build your first feature';

  @override
  String get dateRangeLabel => 'Date range';

  @override
  String get discard => 'Discard';

  @override
  String get distHomeAchieved => 'Achieved';

  @override
  String distHomeAchievedOfTodayLabel(Object target) {
    return 'Achieved of $target';
  }

  @override
  String distHomeAchievedWithElapsedLabel(Object achieved, Object elapsed) {
    return '$achieved achieved · $elapsed elapsed';
  }

  @override
  String get distributorLabel => 'Distributor';

  @override
  String get emptyBody => 'When there is something to show, it will appear here.';

  @override
  String get emptyTitle => 'Nothing here yet';

  @override
  String get enterQuantity => 'Enter quantity';

  @override
  String get errorForbidden => 'You don\'t have access to this.';

  @override
  String get errorNoInternet => 'No internet connection. Check your network and try again.';

  @override
  String get errorNotFound => 'We couldn\'t find that.';

  @override
  String get errorServer => 'The server is having trouble. Try again a little later.';

  @override
  String get errorSessionExpired => 'Your session has ended. Please sign in again.';

  @override
  String get errorTimeout => 'The server took too long to answer. Try again.';

  @override
  String get errorTitle => 'Couldn\'t load';

  @override
  String get errorTooManyRequests => 'Too many tries. Wait a moment and try again.';

  @override
  String get errorWrongCredentials => 'Wrong username or password';

  @override
  String get exitAppDescription => 'Are you sure you want to close the app?';

  @override
  String get exitAppTitle => 'Exit the app?';

  @override
  String get exitButton => 'Exit';

  @override
  String get filtersTitle => 'Filters';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get homeAccessEmpty => 'No permissions were sent with this account.';

  @override
  String homeAccessSubtitle(Object count) {
    return '$count permissions on this account';
  }

  @override
  String get homeAccessTitle => 'Your access';

  @override
  String get homeFigureAccess => 'Permissions';

  @override
  String get homeFigureConnection => 'Connection';

  @override
  String get homeFigureVersion => 'Version';

  @override
  String get homeHeroBody => 'Your workspace is set up and synced.';

  @override
  String get homeHeroTitle => 'Ready for today?';

  @override
  String get loadMoreFailed => 'Couldn\'t load more';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginHeroSubtitle => 'Sign in to manage your orders, outlets and deliveries.';

  @override
  String get loginPasswordHint => 'Your password';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginPasswordRequired => 'Enter your password';

  @override
  String get loginSecure => 'Secured connection';

  @override
  String get loginSubtitle => 'Sign in with your account to continue';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginUsernameHint => 'e.g. name@company.com';

  @override
  String get loginUsernameLabel => 'Username or email';

  @override
  String get loginUsernameRequired => 'Enter your username';

  @override
  String get loginWelcome => 'Welcome back';

  @override
  String get logout => 'Log out';

  @override
  String get logoutMessage => 'You\'ll need to sign in again to use the app.';

  @override
  String get logoutTitle => 'Log out?';

  @override
  String maxQuantity(Object quantity, Object unit) {
    return 'Max $quantity $unit';
  }

  @override
  String get needHelpContactManager => 'Need help? Contact your manager.';

  @override
  String get offline => 'You\'re offline';

  @override
  String get okay => 'Okay';

  @override
  String get online => 'Online';

  @override
  String orderDetailCallName(Object name) {
    return 'Call $name';
  }

  @override
  String orderDetailMrp(Object price) {
    return 'MRP $price';
  }

  @override
  String get orderDetailPaymentSummary => 'Payment summary';

  @override
  String get orderDetailRoleSystemAdmin => 'System admin';

  @override
  String get quickActionsTitle => 'Quick actions';

  @override
  String get quickLanguage => 'Language';

  @override
  String get quickLogout => 'Log out';

  @override
  String get quickProfile => 'Profile';

  @override
  String get quickUiKit => 'UI kit';

  @override
  String get recommended => 'Recommended';

  @override
  String get retry => 'Try again';

  @override
  String get retryButton => 'Retry';

  @override
  String get salesOfficer => 'Sales Officer';

  @override
  String settlementReportCount(Object count) {
    return '$count reports';
  }

  @override
  String settlementReportDownloadFailed(Object name) {
    return 'Could not download $name';
  }

  @override
  String settlementReportDownloadFor(Object name) {
    return 'Download $name';
  }

  @override
  String get settlementReportDownloading => 'Downloading…';

  @override
  String get settlementReportNoViewer => 'No app found to open this file';

  @override
  String settlementReportOpenFor(Object name) {
    return 'Open $name';
  }

  @override
  String get settlementReportPdfTag => 'PDF';

  @override
  String get settlementReportSaved => 'Saved';

  @override
  String get settlementReportTapToDownload => 'Tap to download';

  @override
  String get settlementReportsClose => 'Close';

  @override
  String get settlementReportsEmpty => 'No reports yet';

  @override
  String get settlementReportsHint => 'Tap a report to download it';

  @override
  String get settlementReportsTitle => 'Reports';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get statusOffline => 'Offline';

  @override
  String get statusOnline => 'Online';

  @override
  String get switchLanguage => 'বাংলা';

  @override
  String get switchLanguageHint => 'Switch the app to Bangla';

  @override
  String get uiKitHint => 'See every smart widget';

  @override
  String get uiKitTitle => 'Smart UI kit';

  @override
  String get dashboardAccountRole => 'Role';

  @override
  String dashboardWelcome(Object name) {
    return 'Welcome, $name';
  }

  @override
  String get dashboardWelcomeBody => 'You\'re signed in. Your features will show up here.';

  @override
  String get loginFeatureOrders => 'Orders';

  @override
  String get loginFeatureOutlets => 'Outlets';

  @override
  String get loginFeatureDeliveries => 'Deliveries';

  @override
  String get drawerSettings => 'Settings';

  @override
  String get drawerDeveloper => 'Developer';

  @override
  String get logoutHint => 'Sign out of this device';
}
