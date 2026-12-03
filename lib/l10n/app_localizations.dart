import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('bn'), Locale('en')];

  /// No description provided for @accountOpen.
  ///
  /// In en, this message translates to:
  /// **'Open your account'**
  String get accountOpen;

  /// No description provided for @allFilter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allFilter;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'GBS Sales'**
  String get appName;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(Object version);

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get applyFilters;

  /// No description provided for @batchCol.
  ///
  /// In en, this message translates to:
  /// **'Batch'**
  String get batchCol;

  /// No description provided for @batchValue.
  ///
  /// In en, this message translates to:
  /// **'Batch {batch}'**
  String batchValue(Object batch);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @dashboardAccountLogin.
  ///
  /// In en, this message translates to:
  /// **'Signed in as'**
  String get dashboardAccountLogin;

  /// No description provided for @dashboardAccountPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get dashboardAccountPhone;

  /// No description provided for @dashboardPeriodWithDates.
  ///
  /// In en, this message translates to:
  /// **'{period} · {dates}'**
  String dashboardPeriodWithDates(Object period, Object dates);

  /// No description provided for @dashboardSectionErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load'**
  String get dashboardSectionErrorTitle;

  /// No description provided for @dashboardSectionNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'This section didn\'t load'**
  String get dashboardSectionNotLoaded;

  /// No description provided for @dashboardSectionOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get dashboardSectionOfflineTitle;

  /// No description provided for @dashboardSectionTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get dashboardSectionTryAgain;

  /// No description provided for @dashboardStartBody.
  ///
  /// In en, this message translates to:
  /// **'Add its cards to the dashboard; this one is a placeholder.'**
  String get dashboardStartBody;

  /// No description provided for @dashboardStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Build your first feature'**
  String get dashboardStartTitle;

  /// No description provided for @dateRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get dateRangeLabel;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @distHomeAchieved.
  ///
  /// In en, this message translates to:
  /// **'Achieved'**
  String get distHomeAchieved;

  /// No description provided for @distHomeAchievedOfTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'Achieved of {target}'**
  String distHomeAchievedOfTodayLabel(Object target);

  /// No description provided for @distHomeAchievedWithElapsedLabel.
  ///
  /// In en, this message translates to:
  /// **'{achieved} achieved · {elapsed} elapsed'**
  String distHomeAchievedWithElapsedLabel(Object achieved, Object elapsed);

  /// No description provided for @distributorLabel.
  ///
  /// In en, this message translates to:
  /// **'Distributor'**
  String get distributorLabel;

  /// No description provided for @emptyBody.
  ///
  /// In en, this message translates to:
  /// **'When there is something to show, it will appear here.'**
  String get emptyBody;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyTitle;

  /// No description provided for @enterQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter quantity'**
  String get enterQuantity;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to this.'**
  String get errorForbidden;

  /// No description provided for @errorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your network and try again.'**
  String get errorNoInternet;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find that.'**
  String get errorNotFound;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'The server is having trouble. Try again a little later.'**
  String get errorServer;

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please sign in again.'**
  String get errorSessionExpired;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server took too long to answer. Try again.'**
  String get errorTimeout;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load'**
  String get errorTitle;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a moment and try again.'**
  String get errorTooManyRequests;

  /// No description provided for @errorWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong username or password'**
  String get errorWrongCredentials;

  /// No description provided for @exitAppDescription.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to close the app?'**
  String get exitAppDescription;

  /// No description provided for @exitAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit the app?'**
  String get exitAppTitle;

  /// No description provided for @exitButton.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitButton;

  /// No description provided for @filtersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersTitle;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @homeAccessEmpty.
  ///
  /// In en, this message translates to:
  /// **'No permissions were sent with this account.'**
  String get homeAccessEmpty;

  /// No description provided for @homeAccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} permissions on this account'**
  String homeAccessSubtitle(Object count);

  /// No description provided for @homeAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Your access'**
  String get homeAccessTitle;

  /// No description provided for @homeFigureAccess.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get homeFigureAccess;

  /// No description provided for @homeFigureConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get homeFigureConnection;

  /// No description provided for @homeFigureVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get homeFigureVersion;

  /// No description provided for @homeHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Your workspace is set up and synced.'**
  String get homeHeroBody;

  /// No description provided for @homeHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready for today?'**
  String get homeHeroTitle;

  /// No description provided for @loadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more'**
  String get loadMoreFailed;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginButton;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgotPassword;

  /// No description provided for @loginHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your orders, outlets and deliveries.'**
  String get loginHeroSubtitle;

  /// No description provided for @loginPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get loginPasswordHint;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get loginPasswordRequired;

  /// No description provided for @loginSecure.
  ///
  /// In en, this message translates to:
  /// **'Secured connection'**
  String get loginSecure;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your account to continue'**
  String get loginSubtitle;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. name@company.com'**
  String get loginUsernameHint;

  /// No description provided for @loginUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username or email'**
  String get loginUsernameLabel;

  /// No description provided for @loginUsernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your username'**
  String get loginUsernameRequired;

  /// No description provided for @loginWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginWelcome;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @logoutMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need to sign in again to use the app.'**
  String get logoutMessage;

  /// No description provided for @logoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logoutTitle;

  /// No description provided for @maxQuantity.
  ///
  /// In en, this message translates to:
  /// **'Max {quantity} {unit}'**
  String maxQuantity(Object quantity, Object unit);

  /// No description provided for @needHelpContactManager.
  ///
  /// In en, this message translates to:
  /// **'Need help? Contact your manager.'**
  String get needHelpContactManager;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get offline;

  /// No description provided for @okay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get okay;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @orderDetailCallName.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String orderDetailCallName(Object name);

  /// No description provided for @orderDetailMrp.
  ///
  /// In en, this message translates to:
  /// **'MRP {price}'**
  String orderDetailMrp(Object price);

  /// No description provided for @orderDetailPaymentSummary.
  ///
  /// In en, this message translates to:
  /// **'Payment summary'**
  String get orderDetailPaymentSummary;

  /// No description provided for @orderDetailRoleSystemAdmin.
  ///
  /// In en, this message translates to:
  /// **'System admin'**
  String get orderDetailRoleSystemAdmin;

  /// No description provided for @quickActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActionsTitle;

  /// No description provided for @quickLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get quickLanguage;

  /// No description provided for @quickLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get quickLogout;

  /// No description provided for @quickProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get quickProfile;

  /// No description provided for @quickUiKit.
  ///
  /// In en, this message translates to:
  /// **'UI kit'**
  String get quickUiKit;

  /// No description provided for @recommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get recommended;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryButton;

  /// No description provided for @salesOfficer.
  ///
  /// In en, this message translates to:
  /// **'Sales Officer'**
  String get salesOfficer;

  /// No description provided for @settlementReportCount.
  ///
  /// In en, this message translates to:
  /// **'{count} reports'**
  String settlementReportCount(Object count);

  /// No description provided for @settlementReportDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not download {name}'**
  String settlementReportDownloadFailed(Object name);

  /// No description provided for @settlementReportDownloadFor.
  ///
  /// In en, this message translates to:
  /// **'Download {name}'**
  String settlementReportDownloadFor(Object name);

  /// No description provided for @settlementReportDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get settlementReportDownloading;

  /// No description provided for @settlementReportNoViewer.
  ///
  /// In en, this message translates to:
  /// **'No app found to open this file'**
  String get settlementReportNoViewer;

  /// No description provided for @settlementReportOpenFor.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String settlementReportOpenFor(Object name);

  /// No description provided for @settlementReportPdfTag.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get settlementReportPdfTag;

  /// No description provided for @settlementReportSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get settlementReportSaved;

  /// No description provided for @settlementReportTapToDownload.
  ///
  /// In en, this message translates to:
  /// **'Tap to download'**
  String get settlementReportTapToDownload;

  /// No description provided for @settlementReportsClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get settlementReportsClose;

  /// No description provided for @settlementReportsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reports yet'**
  String get settlementReportsEmpty;

  /// No description provided for @settlementReportsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a report to download it'**
  String get settlementReportsHint;

  /// No description provided for @settlementReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get settlementReportsTitle;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @statusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get statusOffline;

  /// No description provided for @statusOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get statusOnline;

  /// No description provided for @switchLanguage.
  ///
  /// In en, this message translates to:
  /// **'বাংলা'**
  String get switchLanguage;

  /// No description provided for @switchLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'Switch the app to Bangla'**
  String get switchLanguageHint;

  /// No description provided for @uiKitHint.
  ///
  /// In en, this message translates to:
  /// **'See every smart widget'**
  String get uiKitHint;

  /// No description provided for @uiKitTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart UI kit'**
  String get uiKitTitle;

  /// No description provided for @dashboardAccountRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get dashboardAccountRole;

  /// No description provided for @dashboardWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String dashboardWelcome(Object name);

  /// No description provided for @dashboardWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed in. Your features will show up here.'**
  String get dashboardWelcomeBody;

  /// No description provided for @loginFeatureOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get loginFeatureOrders;

  /// No description provided for @loginFeatureOutlets.
  ///
  /// In en, this message translates to:
  /// **'Outlets'**
  String get loginFeatureOutlets;

  /// No description provided for @loginFeatureDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get loginFeatureDeliveries;

  /// No description provided for @drawerSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get drawerSettings;

  /// No description provided for @drawerDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get drawerDeveloper;

  /// No description provided for @logoutHint.
  ///
  /// In en, this message translates to:
  /// **'Sign out of this device'**
  String get logoutHint;

  /// No description provided for @errorOfflineNoData.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline, and this hasn\'t been saved on this phone yet. Connect once to load it.'**
  String get errorOfflineNoData;

  /// No description provided for @homeSummaryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show yet.'**
  String get homeSummaryEmpty;

  /// No description provided for @homeSummaryError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the summary'**
  String get homeSummaryError;

  /// No description provided for @homeSummarySavedAt.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone · {time}'**
  String homeSummarySavedAt(Object time);

  /// No description provided for @homeSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get homeSummaryTitle;

  /// No description provided for @homeSummaryUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String homeSummaryUpdatedAt(Object time);

  /// No description provided for @logoutUnsyncedMessage.
  ///
  /// In en, this message translates to:
  /// **'{count} changes haven\'t reached the server yet. Logging out deletes them from this phone.'**
  String logoutUnsyncedMessage(Object count);

  /// No description provided for @offlineBannerBody.
  ///
  /// In en, this message translates to:
  /// **'You can keep working. What was saved on this phone is shown.'**
  String get offlineBannerBody;

  /// No description provided for @offlineBannerPending.
  ///
  /// In en, this message translates to:
  /// **'{count} changes saved on this phone. They\'ll sync when you\'re back online.'**
  String offlineBannerPending(Object count);

  /// No description provided for @offlineBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get offlineBannerTitle;

  /// No description provided for @offlineLoginExpired.
  ///
  /// In en, this message translates to:
  /// **'No internet, and your last online sign-in was over 30 days ago. Connect to sign in.'**
  String get offlineLoginExpired;

  /// No description provided for @offlineLoginLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong passwords. Connect to the internet to sign in.'**
  String get offlineLoginLocked;

  /// No description provided for @offlineLoginSuccess.
  ///
  /// In en, this message translates to:
  /// **'Signed in offline. Your work will sync once you\'re back online.'**
  String get offlineLoginSuccess;

  /// No description provided for @offlineLoginUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No internet. Sign in online once on this phone, then you can sign in without internet.'**
  String get offlineLoginUnavailable;

  /// No description provided for @offlineLoginWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password. (No internet, so it was checked on this phone.)'**
  String get offlineLoginWrongPassword;

  /// No description provided for @offlineSessionResumed.
  ///
  /// In en, this message translates to:
  /// **'Back online. You\'re fully signed in.'**
  String get offlineSessionResumed;

  /// No description provided for @syncAttempts.
  ///
  /// In en, this message translates to:
  /// **'tried {count}×'**
  String syncAttempts(Object count);

  /// No description provided for @syncBannerFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} changes couldn\'t sync'**
  String syncBannerFailed(Object count);

  /// No description provided for @syncBannerFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to see why and try again.'**
  String get syncBannerFailedBody;

  /// No description provided for @syncBannerSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing {count} changes…'**
  String syncBannerSyncing(Object count);

  /// No description provided for @syncBannerSyncingBody.
  ///
  /// In en, this message translates to:
  /// **'Sending what you did offline to the server.'**
  String get syncBannerSyncingBody;

  /// No description provided for @syncChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Changes ({count})'**
  String syncChangesTitle(Object count);

  /// No description provided for @syncDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get syncDiscard;

  /// No description provided for @syncDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'It never reached the server and will be removed from this phone.'**
  String get syncDiscardMessage;

  /// No description provided for @syncDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this change?'**
  String get syncDiscardTitle;

  /// No description provided for @syncDiscarded.
  ///
  /// In en, this message translates to:
  /// **'Change discarded'**
  String get syncDiscarded;

  /// No description provided for @syncEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Everything you did is on the server. Changes made offline wait here until they sync.'**
  String get syncEmptyBody;

  /// No description provided for @syncEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get syncEmptyTitle;

  /// No description provided for @syncErrorBlocked.
  ///
  /// In en, this message translates to:
  /// **'Waiting on an earlier change that couldn\'t sync.'**
  String get syncErrorBlocked;

  /// No description provided for @syncErrorMissingId.
  ///
  /// In en, this message translates to:
  /// **'The record this belongs to was never created on the server.'**
  String get syncErrorMissingId;

  /// No description provided for @syncErrorRejected.
  ///
  /// In en, this message translates to:
  /// **'The server didn\'t accept this change.'**
  String get syncErrorRejected;

  /// No description provided for @syncHintClear.
  ///
  /// In en, this message translates to:
  /// **'Everything is on the server'**
  String get syncHintClear;

  /// No description provided for @syncHintFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} couldn\'t sync'**
  String syncHintFailed(Object count);

  /// No description provided for @syncHintPending.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting to sync'**
  String syncHintPending(Object count);

  /// No description provided for @syncLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time}'**
  String syncLastSynced(Object time);

  /// No description provided for @syncNeverSynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncNeverSynced;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncOutboxBody.
  ///
  /// In en, this message translates to:
  /// **'Changes made on this phone wait here until the server has them.'**
  String get syncOutboxBody;

  /// No description provided for @syncOutboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Outbox'**
  String get syncOutboxTitle;

  /// No description provided for @syncRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get syncRetry;

  /// No description provided for @syncRetryAll.
  ///
  /// In en, this message translates to:
  /// **'Retry all failed'**
  String get syncRetryAll;

  /// No description provided for @syncRetrying.
  ///
  /// In en, this message translates to:
  /// **'Trying again…'**
  String get syncRetrying;

  /// No description provided for @syncStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get syncStatusFailed;

  /// No description provided for @syncStatusSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get syncStatusSyncing;

  /// No description provided for @syncStatusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get syncStatusWaiting;

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncTitle;

  /// No description provided for @syncVerbCreate.
  ///
  /// In en, this message translates to:
  /// **'new'**
  String get syncVerbCreate;

  /// No description provided for @syncVerbDelete.
  ///
  /// In en, this message translates to:
  /// **'delete'**
  String get syncVerbDelete;

  /// No description provided for @syncVerbUpdate.
  ///
  /// In en, this message translates to:
  /// **'edit'**
  String get syncVerbUpdate;

  /// No description provided for @syncWaitingForNetwork.
  ///
  /// In en, this message translates to:
  /// **'Waiting for internet'**
  String get syncWaitingForNetwork;

  /// No description provided for @socketConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get socketConnected;

  /// No description provided for @socketConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get socketConnecting;

  /// No description provided for @socketOff.
  ///
  /// In en, this message translates to:
  /// **'Off (signed in offline or out)'**
  String get socketOff;

  /// No description provided for @socketReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get socketReconnecting;

  /// No description provided for @socketTitle.
  ///
  /// In en, this message translates to:
  /// **'Live connection'**
  String get socketTitle;

  /// No description provided for @socketUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a valid session'**
  String get socketUnauthorized;

  /// No description provided for @quickLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get quickLeave;

  /// No description provided for @leaveApplyTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply for leave'**
  String get leaveApplyTitle;

  /// No description provided for @leaveCardBody.
  ///
  /// In en, this message translates to:
  /// **'Works offline too: it\'s saved on the phone and sent when you\'re back online.'**
  String get leaveCardBody;

  /// No description provided for @leaveOnlineHint.
  ///
  /// In en, this message translates to:
  /// **'Sent to your approver as soon as you submit.'**
  String get leaveOnlineHint;

  /// No description provided for @leaveOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline: it\'s saved on this phone and sent by itself later.'**
  String get leaveOfflineHint;

  /// No description provided for @leaveTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Leave type'**
  String get leaveTypeLabel;

  /// No description provided for @leaveTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a type'**
  String get leaveTypeHint;

  /// No description provided for @leaveTypeIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Leave type ID'**
  String get leaveTypeIdLabel;

  /// No description provided for @leaveTypesFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the leave types. Enter the type\'s ID, or try again.'**
  String get leaveTypesFailed;

  /// No description provided for @leaveTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a leave type'**
  String get leaveTypeRequired;

  /// No description provided for @leaveDatesLabel.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get leaveDatesLabel;

  /// No description provided for @leaveDatesHint.
  ///
  /// In en, this message translates to:
  /// **'From – to'**
  String get leaveDatesHint;

  /// No description provided for @leaveDatesRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick the dates'**
  String get leaveDatesRequired;

  /// No description provided for @leaveDatesInvalid.
  ///
  /// In en, this message translates to:
  /// **'The end date can\'t be before the start date'**
  String get leaveDatesInvalid;

  /// No description provided for @leaveDaysValue.
  ///
  /// In en, this message translates to:
  /// **'{count} day(s)'**
  String leaveDaysValue(Object count);

  /// No description provided for @leaveReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get leaveReasonLabel;

  /// No description provided for @leaveReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Why you need the leave'**
  String get leaveReasonHint;

  /// No description provided for @leaveReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Write a reason'**
  String get leaveReasonRequired;

  /// No description provided for @leaveNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get leaveNotesLabel;

  /// No description provided for @leaveEmergencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact'**
  String get leaveEmergencyLabel;

  /// No description provided for @leaveEmergencyHint.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get leaveEmergencyHint;

  /// No description provided for @leaveSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get leaveSubmit;

  /// No description provided for @leaveSaveOffline.
  ///
  /// In en, this message translates to:
  /// **'Save — sends when online'**
  String get leaveSaveOffline;

  /// No description provided for @leaveSent.
  ///
  /// In en, this message translates to:
  /// **'Leave application submitted'**
  String get leaveSent;

  /// No description provided for @leaveQueued.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. It will be sent when you\'re online.'**
  String get leaveQueued;

  /// No description provided for @leaveMyTitle.
  ///
  /// In en, this message translates to:
  /// **'My leaves'**
  String get leaveMyTitle;

  /// No description provided for @leaveWaitingTitle.
  ///
  /// In en, this message translates to:
  /// **'On this phone'**
  String get leaveWaitingTitle;

  /// No description provided for @leaveEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No leave requests yet'**
  String get leaveEmptyTitle;

  /// No description provided for @leaveEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your applications and their status show up here.'**
  String get leaveEmptyBody;

  /// No description provided for @leaveStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get leaveStatusPending;

  /// No description provided for @leaveStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get leaveStatusApproved;

  /// No description provided for @leaveStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get leaveStatusRejected;

  /// No description provided for @leaveStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get leaveStatusCancelled;

  /// No description provided for @leaveStatusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Not sent yet'**
  String get leaveStatusWaiting;

  /// No description provided for @leaveStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Not accepted'**
  String get leaveStatusFailed;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
