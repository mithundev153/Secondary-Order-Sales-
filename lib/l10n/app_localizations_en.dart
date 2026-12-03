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

  @override
  String get errorOfflineNoData =>
      'You\'re offline, and this hasn\'t been saved on this phone yet. Connect once to load it.';

  @override
  String get homeSummaryEmpty => 'Nothing to show yet.';

  @override
  String get homeSummaryError => 'Couldn\'t load the summary';

  @override
  String homeSummarySavedAt(Object time) {
    return 'Saved on this phone · $time';
  }

  @override
  String get homeSummaryTitle => 'Summary';

  @override
  String homeSummaryUpdatedAt(Object time) {
    return 'Updated $time';
  }

  @override
  String logoutUnsyncedMessage(Object count) {
    return '$count changes haven\'t reached the server yet. Logging out deletes them from this phone.';
  }

  @override
  String get offlineBannerBody => 'You can keep working. What was saved on this phone is shown.';

  @override
  String offlineBannerPending(Object count) {
    return '$count changes saved on this phone. They\'ll sync when you\'re back online.';
  }

  @override
  String get offlineBannerTitle => 'You\'re offline';

  @override
  String get offlineLoginExpired =>
      'No internet, and your last online sign-in was over 30 days ago. Connect to sign in.';

  @override
  String get offlineLoginLocked => 'Too many wrong passwords. Connect to the internet to sign in.';

  @override
  String get offlineLoginSuccess => 'Signed in offline. Your work will sync once you\'re back online.';

  @override
  String get offlineLoginUnavailable =>
      'No internet. Sign in online once on this phone, then you can sign in without internet.';

  @override
  String get offlineLoginWrongPassword => 'Wrong password. (No internet, so it was checked on this phone.)';

  @override
  String get offlineSessionResumed => 'Back online. You\'re fully signed in.';

  @override
  String syncAttempts(Object count) {
    return 'tried $count×';
  }

  @override
  String syncBannerFailed(Object count) {
    return '$count changes couldn\'t sync';
  }

  @override
  String get syncBannerFailedBody => 'Tap to see why and try again.';

  @override
  String syncBannerSyncing(Object count) {
    return 'Syncing $count changes…';
  }

  @override
  String get syncBannerSyncingBody => 'Sending what you did offline to the server.';

  @override
  String syncChangesTitle(Object count) {
    return 'Changes ($count)';
  }

  @override
  String get syncDiscard => 'Discard';

  @override
  String get syncDiscardMessage => 'It never reached the server and will be removed from this phone.';

  @override
  String get syncDiscardTitle => 'Discard this change?';

  @override
  String get syncDiscarded => 'Change discarded';

  @override
  String get syncEmptyBody => 'Everything you did is on the server. Changes made offline wait here until they sync.';

  @override
  String get syncEmptyTitle => 'All caught up';

  @override
  String get syncErrorBlocked => 'Waiting on an earlier change that couldn\'t sync.';

  @override
  String get syncErrorMissingId => 'The record this belongs to was never created on the server.';

  @override
  String get syncErrorRejected => 'The server didn\'t accept this change.';

  @override
  String get syncHintClear => 'Everything is on the server';

  @override
  String syncHintFailed(Object count) {
    return '$count couldn\'t sync';
  }

  @override
  String syncHintPending(Object count) {
    return '$count waiting to sync';
  }

  @override
  String syncLastSynced(Object time) {
    return 'Last synced $time';
  }

  @override
  String get syncNeverSynced => 'Not synced yet';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncOutboxBody => 'Changes made on this phone wait here until the server has them.';

  @override
  String get syncOutboxTitle => 'Outbox';

  @override
  String get syncRetry => 'Try again';

  @override
  String get syncRetryAll => 'Retry all failed';

  @override
  String get syncRetrying => 'Trying again…';

  @override
  String get syncStatusFailed => 'Failed';

  @override
  String get syncStatusSyncing => 'Syncing';

  @override
  String get syncStatusWaiting => 'Waiting';

  @override
  String get syncTitle => 'Sync';

  @override
  String get syncVerbCreate => 'new';

  @override
  String get syncVerbDelete => 'delete';

  @override
  String get syncVerbUpdate => 'edit';

  @override
  String get syncWaitingForNetwork => 'Waiting for internet';

  @override
  String get socketConnected => 'Connected';

  @override
  String get socketConnecting => 'Connecting…';

  @override
  String get socketOff => 'Off (signed in offline or out)';

  @override
  String get socketReconnecting => 'Reconnecting…';

  @override
  String get socketTitle => 'Live connection';

  @override
  String get socketUnauthorized => 'Waiting for a valid session';

  @override
  String get quickLeave => 'Leave';

  @override
  String get leaveApplyTitle => 'Apply for leave';

  @override
  String get leaveCardBody => 'Works offline too: it\'s saved on the phone and sent when you\'re back online.';

  @override
  String get leaveOnlineHint => 'Sent to your approver as soon as you submit.';

  @override
  String get leaveOfflineHint => 'You\'re offline: it\'s saved on this phone and sent by itself later.';

  @override
  String get leaveTypeLabel => 'Leave type';

  @override
  String get leaveTypeHint => 'Choose a type';

  @override
  String get leaveTypeIdLabel => 'Leave type ID';

  @override
  String get leaveTypesFailed => 'Couldn\'t load the leave types. Enter the type\'s ID, or try again.';

  @override
  String get leaveTypeRequired => 'Choose a leave type';

  @override
  String get leaveDatesLabel => 'Dates';

  @override
  String get leaveDatesHint => 'From – to';

  @override
  String get leaveDatesRequired => 'Pick the dates';

  @override
  String get leaveDatesInvalid => 'The end date can\'t be before the start date';

  @override
  String leaveDaysValue(Object count) {
    return '$count day(s)';
  }

  @override
  String get leaveReasonLabel => 'Reason';

  @override
  String get leaveReasonHint => 'Why you need the leave';

  @override
  String get leaveReasonRequired => 'Write a reason';

  @override
  String get leaveNotesLabel => 'Notes';

  @override
  String get leaveEmergencyLabel => 'Emergency contact';

  @override
  String get leaveEmergencyHint => 'Phone number';

  @override
  String get leaveSubmit => 'Submit';

  @override
  String get leaveSaveOffline => 'Save — sends when online';

  @override
  String get leaveSent => 'Leave application submitted';

  @override
  String get leaveQueued => 'Saved on this phone. It will be sent when you\'re online.';

  @override
  String get leaveMyTitle => 'My leaves';

  @override
  String get leaveWaitingTitle => 'On this phone';

  @override
  String get leaveEmptyTitle => 'No leave requests yet';

  @override
  String get leaveEmptyBody => 'Your applications and their status show up here.';

  @override
  String get leaveStatusPending => 'Pending';

  @override
  String get leaveStatusApproved => 'Approved';

  @override
  String get leaveStatusRejected => 'Rejected';

  @override
  String get leaveStatusCancelled => 'Cancelled';

  @override
  String get leaveStatusWaiting => 'Not sent yet';

  @override
  String get leaveStatusFailed => 'Not accepted';
}
