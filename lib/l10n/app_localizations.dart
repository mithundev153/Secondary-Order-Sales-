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
  /// **'Secondary Sales'**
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
  /// **'Take orders for your outlets, with trade offers and stock worked out for you.'**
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

  /// No description provided for @drawerPrimaryOrder.
  ///
  /// In en, this message translates to:
  /// **'Primary order'**
  String get drawerPrimaryOrder;

  /// No description provided for @poNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New primary order'**
  String get poNewTitle;

  /// No description provided for @poNewHint.
  ///
  /// In en, this message translates to:
  /// **'Order stock from the company'**
  String get poNewHint;

  /// No description provided for @poOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'My primary orders'**
  String get poOrdersTitle;

  /// No description provided for @poOrdersHint.
  ///
  /// In en, this message translates to:
  /// **'Status of what you ordered'**
  String get poOrdersHint;

  /// No description provided for @poOrdersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} orders'**
  String poOrdersCount(Object count);

  /// No description provided for @poStepPick.
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 2 · Pick products'**
  String get poStepPick;

  /// No description provided for @poStepReview.
  ///
  /// In en, this message translates to:
  /// **'Step 2 of 2 · Review and submit'**
  String get poStepReview;

  /// No description provided for @poSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or code'**
  String get poSearchHint;

  /// No description provided for @poNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get poNoProducts;

  /// No description provided for @poNoProductsBody.
  ///
  /// In en, this message translates to:
  /// **'Try another category or search.'**
  String get poNoProductsBody;

  /// No description provided for @poMrp.
  ///
  /// In en, this message translates to:
  /// **'MRP {price}'**
  String poMrp(Object price);

  /// No description provided for @poNoPrice.
  ///
  /// In en, this message translates to:
  /// **'No price'**
  String get poNoPrice;

  /// No description provided for @poPerPack.
  ///
  /// In en, this message translates to:
  /// **'per {pack}'**
  String poPerPack(Object pack);

  /// No description provided for @poEnterQty.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get poEnterQty;

  /// No description provided for @poCartSummary.
  ///
  /// In en, this message translates to:
  /// **'{lines} products · {qty} qty'**
  String poCartSummary(Object lines, Object qty);

  /// No description provided for @poReviewButton.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get poReviewButton;

  /// No description provided for @poLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this order?'**
  String get poLeaveTitle;

  /// No description provided for @poLeaveMessage.
  ///
  /// In en, this message translates to:
  /// **'The products you picked will be removed.'**
  String get poLeaveMessage;

  /// No description provided for @poLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get poLeaveConfirm;

  /// No description provided for @poReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review order'**
  String get poReviewTitle;

  /// No description provided for @poNetPayable.
  ///
  /// In en, this message translates to:
  /// **'Net payable'**
  String get poNetPayable;

  /// No description provided for @poFigureLines.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get poFigureLines;

  /// No description provided for @poFigureQty.
  ///
  /// In en, this message translates to:
  /// **'Total quantity'**
  String get poFigureQty;

  /// No description provided for @poUnpricedNote.
  ///
  /// In en, this message translates to:
  /// **'{count} products have no distributor price and count as ৳0.'**
  String poUnpricedNote(Object count);

  /// No description provided for @poLinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Order lines'**
  String get poLinesTitle;

  /// No description provided for @poAddMore.
  ///
  /// In en, this message translates to:
  /// **'Add more'**
  String get poAddMore;

  /// No description provided for @poRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get poRemove;

  /// No description provided for @poTotalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get poTotalsTitle;

  /// No description provided for @poSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get poSubtotal;

  /// No description provided for @poRounding.
  ///
  /// In en, this message translates to:
  /// **'Rounding'**
  String get poRounding;

  /// No description provided for @poNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get poNoteTitle;

  /// No description provided for @poNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Anything the company should know (optional)'**
  String get poNoteHint;

  /// No description provided for @poApprovalHint.
  ///
  /// In en, this message translates to:
  /// **'After you submit, the order goes to the company for approval.'**
  String get poApprovalHint;

  /// No description provided for @poSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit order'**
  String get poSubmit;

  /// No description provided for @poConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit this order?'**
  String get poConfirmTitle;

  /// No description provided for @poConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'{count} products, {total} in all. It goes to the company for approval.'**
  String poConfirmMessage(Object count, Object total);

  /// No description provided for @poConfirmSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get poConfirmSubmit;

  /// No description provided for @poBackToEdit.
  ///
  /// In en, this message translates to:
  /// **'Back to edit'**
  String get poBackToEdit;

  /// No description provided for @poSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Order submitted'**
  String get poSuccessTitle;

  /// No description provided for @poSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'The company will review it. You\'ll see its status in My primary orders.'**
  String get poSuccessBody;

  /// No description provided for @poBackToDashboard.
  ///
  /// In en, this message translates to:
  /// **'Back to dashboard'**
  String get poBackToDashboard;

  /// No description provided for @poAllOrders.
  ///
  /// In en, this message translates to:
  /// **'All orders'**
  String get poAllOrders;

  /// No description provided for @poNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders here'**
  String get poNoOrders;

  /// No description provided for @poNoOrdersBody.
  ///
  /// In en, this message translates to:
  /// **'Orders you submit show up here with their status.'**
  String get poNoOrdersBody;

  /// No description provided for @poStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending approval'**
  String get poStatusPending;

  /// No description provided for @poStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get poStatusApproved;

  /// No description provided for @poStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get poStatusRejected;

  /// No description provided for @poStatusReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get poStatusReceived;

  /// No description provided for @tabDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get tabDashboard;

  /// No description provided for @tabOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get tabOrders;

  /// No description provided for @poDashMonthValue.
  ///
  /// In en, this message translates to:
  /// **'Ordered in {month}'**
  String poDashMonthValue(Object month);

  /// No description provided for @poDashOrdersThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Orders this month'**
  String get poDashOrdersThisMonth;

  /// No description provided for @poDashOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'Awaiting (pending + approved)'**
  String get poDashOnTheWay;

  /// No description provided for @poDashStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Orders by status'**
  String get poDashStatusTitle;

  /// No description provided for @poDashTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get poDashTrendTitle;

  /// No description provided for @poDashTrendBody.
  ///
  /// In en, this message translates to:
  /// **'Order value per month (rejected left out)'**
  String get poDashTrendBody;

  /// No description provided for @poDashRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Latest orders'**
  String get poDashRecentTitle;

  /// No description provided for @poQuickNew.
  ///
  /// In en, this message translates to:
  /// **'New order'**
  String get poQuickNew;

  /// No description provided for @poQuickOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get poQuickOrders;

  /// No description provided for @poShowAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get poShowAll;

  /// No description provided for @poDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Order details'**
  String get poDetailTitle;

  /// No description provided for @poTimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get poTimelineTitle;

  /// No description provided for @poStepSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get poStepSubmitted;

  /// No description provided for @poStepWaiting.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get poStepWaiting;

  /// No description provided for @poReceiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Goods received?'**
  String get poReceiveTitle;

  /// No description provided for @poReceiveMessage.
  ///
  /// In en, this message translates to:
  /// **'Confirm that everything in {number} has arrived.'**
  String poReceiveMessage(Object number);

  /// No description provided for @poReceiveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm receipt'**
  String get poReceiveConfirm;

  /// No description provided for @poReceived.
  ///
  /// In en, this message translates to:
  /// **'Order received'**
  String get poReceived;

  /// No description provided for @poReceivedQty.
  ///
  /// In en, this message translates to:
  /// **'Received {qty}'**
  String poReceivedQty(Object qty);

  /// No description provided for @poOrdersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by order number'**
  String get poOrdersSearchHint;

  /// No description provided for @poFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter by status'**
  String get poFilterTitle;

  /// No description provided for @poFilterBody.
  ///
  /// In en, this message translates to:
  /// **'Show only the orders in one status.'**
  String get poFilterBody;

  /// No description provided for @poFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String poFilterActive(Object status);

  /// No description provided for @poOrdersFound.
  ///
  /// In en, this message translates to:
  /// **'{count} orders'**
  String poOrdersFound(Object count);

  /// No description provided for @poDashNewBody.
  ///
  /// In en, this message translates to:
  /// **'Pick products, review, submit — it goes to the company for approval.'**
  String get poDashNewBody;

  /// No description provided for @poDashGlanceTitle.
  ///
  /// In en, this message translates to:
  /// **'This month at a glance'**
  String get poDashGlanceTitle;

  /// No description provided for @poDashAverage.
  ///
  /// In en, this message translates to:
  /// **'Average order'**
  String get poDashAverage;

  /// No description provided for @poDashLargest.
  ///
  /// In en, this message translates to:
  /// **'Largest order'**
  String get poDashLargest;

  /// No description provided for @poDashReceived.
  ///
  /// In en, this message translates to:
  /// **'Orders received'**
  String get poDashReceived;

  /// No description provided for @poDashAttentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs your attention'**
  String get poDashAttentionTitle;

  /// No description provided for @poDashAttentionClear.
  ///
  /// In en, this message translates to:
  /// **'All clear — nothing waiting on you.'**
  String get poDashAttentionClear;

  /// No description provided for @poDashAttentionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} orders waiting on you'**
  String poDashAttentionCount(Object count);

  /// No description provided for @poDashToReceive.
  ///
  /// In en, this message translates to:
  /// **'Approved — confirm when the goods arrive'**
  String get poDashToReceive;

  /// No description provided for @poDashRejectedSeeWhy.
  ///
  /// In en, this message translates to:
  /// **'Rejected — see why'**
  String get poDashRejectedSeeWhy;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @profileOrdersPlaced.
  ///
  /// In en, this message translates to:
  /// **'Orders placed'**
  String get profileOrdersPlaced;

  /// No description provided for @profileAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccountTitle;

  /// No description provided for @profileUserId.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get profileUserId;

  /// No description provided for @profileAppTitle.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get profileAppTitle;

  /// No description provided for @profileVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get profileVersion;

  /// No description provided for @profileServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get profileServer;

  /// No description provided for @drawerSecondaryOrder.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get drawerSecondaryOrder;

  /// No description provided for @soNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Secondary order'**
  String get soNewTitle;

  /// No description provided for @soNewHint.
  ///
  /// In en, this message translates to:
  /// **'Take an order for an outlet'**
  String get soNewHint;

  /// No description provided for @soOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'My orders'**
  String get soOrdersTitle;

  /// No description provided for @soOrdersHint.
  ///
  /// In en, this message translates to:
  /// **'Every order and its status'**
  String get soOrdersHint;

  /// No description provided for @soOrdersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} orders'**
  String soOrdersCount(Object count);

  /// No description provided for @soOrdersFound.
  ///
  /// In en, this message translates to:
  /// **'{count} orders'**
  String soOrdersFound(Object count);

  /// No description provided for @soOrdersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by order number or outlet'**
  String get soOrdersSearchHint;

  /// No description provided for @soStepOutlet.
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 3 · Outlet'**
  String get soStepOutlet;

  /// No description provided for @soStepProducts.
  ///
  /// In en, this message translates to:
  /// **'Step 2 of 3 · Products'**
  String get soStepProducts;

  /// No description provided for @soStepReview.
  ///
  /// In en, this message translates to:
  /// **'Step 3 of 3 · Review and submit'**
  String get soStepReview;

  /// No description provided for @soOutletSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search outlet by name, code, owner or market'**
  String get soOutletSearchHint;

  /// No description provided for @soNoOutlets.
  ///
  /// In en, this message translates to:
  /// **'No outlets found'**
  String get soNoOutlets;

  /// No description provided for @soNoOutletsBody.
  ///
  /// In en, this message translates to:
  /// **'Try another name or code.'**
  String get soNoOutletsBody;

  /// No description provided for @soDue.
  ///
  /// In en, this message translates to:
  /// **'Due {amount}'**
  String soDue(Object amount);

  /// No description provided for @soChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get soChange;

  /// No description provided for @soOutlet.
  ///
  /// In en, this message translates to:
  /// **'Outlet'**
  String get soOutlet;

  /// No description provided for @soProductSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or code'**
  String get soProductSearchHint;

  /// No description provided for @soNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get soNoProducts;

  /// No description provided for @soNoProductsBody.
  ///
  /// In en, this message translates to:
  /// **'Try another category or search.'**
  String get soNoProductsBody;

  /// No description provided for @soMrp.
  ///
  /// In en, this message translates to:
  /// **'MRP {price}'**
  String soMrp(Object price);

  /// No description provided for @soPerPack.
  ///
  /// In en, this message translates to:
  /// **'per {pack}'**
  String soPerPack(Object pack);

  /// No description provided for @soMsl.
  ///
  /// In en, this message translates to:
  /// **'MSL'**
  String get soMsl;

  /// No description provided for @soStock.
  ///
  /// In en, this message translates to:
  /// **'Stock {qty} {pack}'**
  String soStock(Object qty, Object pack);

  /// No description provided for @soOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get soOutOfStock;

  /// No description provided for @soOverStock.
  ///
  /// In en, this message translates to:
  /// **'More than the stock'**
  String get soOverStock;

  /// No description provided for @soOfferFreeGoods.
  ///
  /// In en, this message translates to:
  /// **'Buy {buy} get {free}'**
  String soOfferFreeGoods(Object buy, Object free);

  /// No description provided for @soOfferDiscount.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off'**
  String soOfferDiscount(Object percent);

  /// No description provided for @soOfferDiscountFrom.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off from {qty}'**
  String soOfferDiscountFrom(Object percent, Object qty);

  /// No description provided for @soEnterQty.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get soEnterQty;

  /// No description provided for @soCartSummary.
  ///
  /// In en, this message translates to:
  /// **'{lines} products · {qty} qty'**
  String soCartSummary(Object lines, Object qty);

  /// No description provided for @soReviewButton.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get soReviewButton;

  /// No description provided for @soLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this order?'**
  String get soLeaveTitle;

  /// No description provided for @soLeaveMessage.
  ///
  /// In en, this message translates to:
  /// **'The products you picked will be removed.'**
  String get soLeaveMessage;

  /// No description provided for @soLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get soLeaveConfirm;

  /// No description provided for @soReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review order'**
  String get soReviewTitle;

  /// No description provided for @soNetPayable.
  ///
  /// In en, this message translates to:
  /// **'Net payable'**
  String get soNetPayable;

  /// No description provided for @soYouSave.
  ///
  /// In en, this message translates to:
  /// **'You save {amount}'**
  String soYouSave(Object amount);

  /// No description provided for @soFigureLines.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get soFigureLines;

  /// No description provided for @soFigureQty.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get soFigureQty;

  /// No description provided for @soFreeItems.
  ///
  /// In en, this message translates to:
  /// **'Free items'**
  String get soFreeItems;

  /// No description provided for @soPieces.
  ///
  /// In en, this message translates to:
  /// **'{qty} pcs'**
  String soPieces(Object qty);

  /// No description provided for @soNextOffer.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} more to get {percent}% off the whole order.'**
  String soNextOffer(Object amount, Object percent);

  /// No description provided for @soOverStockNote.
  ///
  /// In en, this message translates to:
  /// **'{count} products ask for more than the stock.'**
  String soOverStockNote(Object count);

  /// No description provided for @soOverStockSubmit.
  ///
  /// In en, this message translates to:
  /// **'Not enough stock: {product}'**
  String soOverStockSubmit(Object product);

  /// No description provided for @soLinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Order lines'**
  String get soLinesTitle;

  /// No description provided for @soAddMore.
  ///
  /// In en, this message translates to:
  /// **'Add more'**
  String get soAddMore;

  /// No description provided for @soRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get soRemove;

  /// No description provided for @soFreeGot.
  ///
  /// In en, this message translates to:
  /// **'{qty} free'**
  String soFreeGot(Object qty);

  /// No description provided for @soDiscountGot.
  ///
  /// In en, this message translates to:
  /// **'{amount} off'**
  String soDiscountGot(Object amount);

  /// No description provided for @soPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get soPaymentTitle;

  /// No description provided for @soPaymentCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get soPaymentCash;

  /// No description provided for @soPaymentCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get soPaymentCredit;

  /// No description provided for @soCreditDueNote.
  ///
  /// In en, this message translates to:
  /// **'This outlet already owes {due}.'**
  String soCreditDueNote(Object due);

  /// No description provided for @soDeliveryDate.
  ///
  /// In en, this message translates to:
  /// **'Delivery date'**
  String get soDeliveryDate;

  /// No description provided for @soTotalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get soTotalsTitle;

  /// No description provided for @soGross.
  ///
  /// In en, this message translates to:
  /// **'Gross'**
  String get soGross;

  /// No description provided for @soProductDiscount.
  ///
  /// In en, this message translates to:
  /// **'Product offers'**
  String get soProductDiscount;

  /// No description provided for @soInvoiceDiscount.
  ///
  /// In en, this message translates to:
  /// **'Invoice offer ({percent}%)'**
  String soInvoiceDiscount(Object percent);

  /// No description provided for @soInvoiceDiscountPlain.
  ///
  /// In en, this message translates to:
  /// **'Invoice offer'**
  String get soInvoiceDiscountPlain;

  /// No description provided for @soDiscountTotal.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get soDiscountTotal;

  /// No description provided for @soRounding.
  ///
  /// In en, this message translates to:
  /// **'Rounding'**
  String get soRounding;

  /// No description provided for @soNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get soNoteTitle;

  /// No description provided for @soNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Anything the distributor should know (optional)'**
  String get soNoteHint;

  /// No description provided for @soSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit order'**
  String get soSubmit;

  /// No description provided for @soConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit this order?'**
  String get soConfirmTitle;

  /// No description provided for @soConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'{outlet}: {count} products, {total} in all.'**
  String soConfirmMessage(Object outlet, Object count, Object total);

  /// No description provided for @soConfirmSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get soConfirmSubmit;

  /// No description provided for @soBackToEdit.
  ///
  /// In en, this message translates to:
  /// **'Back to edit'**
  String get soBackToEdit;

  /// No description provided for @soSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Order placed'**
  String get soSuccessTitle;

  /// No description provided for @soSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'The distributor will confirm it. You\'ll see its status in My orders.'**
  String get soSuccessBody;

  /// No description provided for @soSuccessOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline, so it\'s saved on this phone. It goes out by itself when you\'re back online.'**
  String get soSuccessOfflineBody;

  /// No description provided for @soBackToDashboard.
  ///
  /// In en, this message translates to:
  /// **'Back to dashboard'**
  String get soBackToDashboard;

  /// No description provided for @soDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Order details'**
  String get soDetailTitle;

  /// No description provided for @soTimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get soTimelineTitle;

  /// No description provided for @soStepWaiting.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get soStepWaiting;

  /// No description provided for @soCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this order?'**
  String get soCancelTitle;

  /// No description provided for @soCancelMessage.
  ///
  /// In en, this message translates to:
  /// **'{number} will be cancelled. The distributor won\'t deliver it.'**
  String soCancelMessage(Object number);

  /// No description provided for @soCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get soCancelConfirm;

  /// No description provided for @soKeepOrder.
  ///
  /// In en, this message translates to:
  /// **'Keep order'**
  String get soKeepOrder;

  /// No description provided for @soCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get soCancelled;

  /// No description provided for @soAllOrders.
  ///
  /// In en, this message translates to:
  /// **'All orders'**
  String get soAllOrders;

  /// No description provided for @soNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders here'**
  String get soNoOrders;

  /// No description provided for @soNoOrdersBody.
  ///
  /// In en, this message translates to:
  /// **'Orders you take show up here with their status.'**
  String get soNoOrdersBody;

  /// No description provided for @soFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter by status'**
  String get soFilterTitle;

  /// No description provided for @soFilterBody.
  ///
  /// In en, this message translates to:
  /// **'Show only the orders in one status.'**
  String get soFilterBody;

  /// No description provided for @soFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String soFilterActive(Object status);

  /// No description provided for @soStatusSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved on phone'**
  String get soStatusSaved;

  /// No description provided for @soStatusPlaced.
  ///
  /// In en, this message translates to:
  /// **'Placed'**
  String get soStatusPlaced;

  /// No description provided for @soStatusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get soStatusConfirmed;

  /// No description provided for @soStatusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get soStatusDelivered;

  /// No description provided for @soStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get soStatusCancelled;

  /// No description provided for @soDashMonthValue.
  ///
  /// In en, this message translates to:
  /// **'Sales in {month}'**
  String soDashMonthValue(Object month);

  /// No description provided for @soDashOrdersThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get soDashOrdersThisMonth;

  /// No description provided for @soDashOutlets.
  ///
  /// In en, this message translates to:
  /// **'Outlets'**
  String get soDashOutlets;

  /// No description provided for @soDashOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'Awaiting'**
  String get soDashOnTheWay;

  /// No description provided for @soDashAttentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs your attention'**
  String get soDashAttentionTitle;

  /// No description provided for @soDashAttentionClear.
  ///
  /// In en, this message translates to:
  /// **'All clear — nothing waiting on you.'**
  String get soDashAttentionClear;

  /// No description provided for @soDashAttentionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} orders need you'**
  String soDashAttentionCount(Object count);

  /// No description provided for @soDashSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved on phone — sends when online'**
  String get soDashSaved;

  /// No description provided for @soDashToDeliver.
  ///
  /// In en, this message translates to:
  /// **'Confirmed — due for delivery'**
  String get soDashToDeliver;

  /// No description provided for @soDashCancelledSeeWhy.
  ///
  /// In en, this message translates to:
  /// **'Cancelled — see why'**
  String get soDashCancelledSeeWhy;

  /// No description provided for @soDashTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get soDashTrendTitle;

  /// No description provided for @soDashTrendBody.
  ///
  /// In en, this message translates to:
  /// **'Sales per month (cancelled left out)'**
  String get soDashTrendBody;

  /// No description provided for @soAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get soAddress;

  /// No description provided for @soAnotherOrder.
  ///
  /// In en, this message translates to:
  /// **'Another order'**
  String get soAnotherOrder;

  /// No description provided for @soApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get soApply;

  /// No description provided for @soChangeOutlet.
  ///
  /// In en, this message translates to:
  /// **'Change outlet'**
  String get soChangeOutlet;

  /// No description provided for @soConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Order confirmed'**
  String get soConfirmedTitle;

  /// No description provided for @soDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get soDueLabel;

  /// No description provided for @soEditItems.
  ///
  /// In en, this message translates to:
  /// **'Edit items'**
  String get soEditItems;

  /// No description provided for @soExpDelivery.
  ///
  /// In en, this message translates to:
  /// **'Exp. delivery'**
  String get soExpDelivery;

  /// No description provided for @soFilterInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock only'**
  String get soFilterInStock;

  /// No description provided for @soFilterMsl.
  ///
  /// In en, this message translates to:
  /// **'MSL products only'**
  String get soFilterMsl;

  /// No description provided for @soFilterWithOffer.
  ///
  /// In en, this message translates to:
  /// **'With trade offer'**
  String get soFilterWithOffer;

  /// No description provided for @soFiltersApplied.
  ///
  /// In en, this message translates to:
  /// **'{count} filters'**
  String soFiltersApplied(Object count);

  /// No description provided for @soFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get soFree;

  /// No description provided for @soFreeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} free'**
  String soFreeCount(Object count);

  /// No description provided for @soInDays.
  ///
  /// In en, this message translates to:
  /// **'In {days} days'**
  String soInDays(Object days);

  /// No description provided for @soItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get soItems;

  /// No description provided for @soItemsSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Items subtotal'**
  String get soItemsSubtotal;

  /// No description provided for @soMarket.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get soMarket;

  /// No description provided for @soNoMoreOrders.
  ///
  /// In en, this message translates to:
  /// **'No more orders'**
  String get soNoMoreOrders;

  /// No description provided for @soNoSelected.
  ///
  /// In en, this message translates to:
  /// **'No products selected yet.'**
  String get soNoSelected;

  /// No description provided for @soNotSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Not submitted'**
  String get soNotSubmitted;

  /// No description provided for @soOfferApplied.
  ///
  /// In en, this message translates to:
  /// **'Trade offer applied'**
  String get soOfferApplied;

  /// No description provided for @soOfferBanner.
  ///
  /// In en, this message translates to:
  /// **'Offers save this outlet {amount}'**
  String soOfferBanner(Object amount);

  /// No description provided for @soOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get soOptional;

  /// No description provided for @soOrderDate.
  ///
  /// In en, this message translates to:
  /// **'Order date'**
  String get soOrderDate;

  /// No description provided for @soOrderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order number'**
  String get soOrderNumber;

  /// No description provided for @soOrderNumberOnSubmit.
  ///
  /// In en, this message translates to:
  /// **'Given on submit'**
  String get soOrderNumberOnSubmit;

  /// No description provided for @soOrderValue.
  ///
  /// In en, this message translates to:
  /// **'Order value'**
  String get soOrderValue;

  /// No description provided for @soOrdered.
  ///
  /// In en, this message translates to:
  /// **'Ordered'**
  String get soOrdered;

  /// No description provided for @soOutletAndTeam.
  ///
  /// In en, this message translates to:
  /// **'Outlet & team'**
  String get soOutletAndTeam;

  /// No description provided for @soOutletPhone.
  ///
  /// In en, this message translates to:
  /// **'Outlet phone'**
  String get soOutletPhone;

  /// No description provided for @soOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get soOwner;

  /// No description provided for @soPaymentAndDelivery.
  ///
  /// In en, this message translates to:
  /// **'Payment & delivery'**
  String get soPaymentAndDelivery;

  /// No description provided for @soPaymentSummary.
  ///
  /// In en, this message translates to:
  /// **'Payment summary'**
  String get soPaymentSummary;

  /// No description provided for @soPickOutlet.
  ///
  /// In en, this message translates to:
  /// **'Pick an outlet'**
  String get soPickOutlet;

  /// No description provided for @soProductCount.
  ///
  /// In en, this message translates to:
  /// **'{count} products'**
  String soProductCount(Object count);

  /// No description provided for @soProductsTab.
  ///
  /// In en, this message translates to:
  /// **'Products ({count})'**
  String soProductsTab(Object count);

  /// No description provided for @soQtyTotal.
  ///
  /// In en, this message translates to:
  /// **'Qty {qty}'**
  String soQtyTotal(Object qty);

  /// No description provided for @soReviewOrderBtn.
  ///
  /// In en, this message translates to:
  /// **'Review order ({amount})'**
  String soReviewOrderBtn(Object amount);

  /// No description provided for @soSavedOnPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone'**
  String get soSavedOnPhoneTitle;

  /// No description provided for @soSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No orders match \"{search}\"'**
  String soSearchNoResults(Object search);

  /// No description provided for @soSelectedTab.
  ///
  /// In en, this message translates to:
  /// **'Selected ({count})'**
  String soSelectedTab(Object count);

  /// No description provided for @soSendsWhenOnline.
  ///
  /// In en, this message translates to:
  /// **'Sends when online'**
  String get soSendsWhenOnline;

  /// No description provided for @soTakenBy.
  ///
  /// In en, this message translates to:
  /// **'Taken by'**
  String get soTakenBy;

  /// No description provided for @soToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get soToday;

  /// No description provided for @soTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get soTomorrow;

  /// No description provided for @soTp.
  ///
  /// In en, this message translates to:
  /// **'TP {price}'**
  String soTp(Object price);

  /// No description provided for @soTpPer.
  ///
  /// In en, this message translates to:
  /// **'TP {price} / {pack}'**
  String soTpPer(Object price, Object pack);

  /// No description provided for @soViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View order details'**
  String get soViewDetails;

  /// No description provided for @soWorth.
  ///
  /// In en, this message translates to:
  /// **'Worth {amount}'**
  String soWorth(Object amount);

  /// No description provided for @soDetailsAfterSync.
  ///
  /// In en, this message translates to:
  /// **'Details open once the order is sent.'**
  String get soDetailsAfterSync;

  /// No description provided for @soStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get soStatus;

  /// No description provided for @soFromDate.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get soFromDate;

  /// No description provided for @soToDate.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get soToDate;

  /// No description provided for @soFilterStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get soFilterStock;

  /// No description provided for @soInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get soInStock;

  /// No description provided for @soFilterOffer.
  ///
  /// In en, this message translates to:
  /// **'Trade offer'**
  String get soFilterOffer;

  /// No description provided for @soWithOffer.
  ///
  /// In en, this message translates to:
  /// **'With offer'**
  String get soWithOffer;

  /// No description provided for @soNoOffer.
  ///
  /// In en, this message translates to:
  /// **'No offer'**
  String get soNoOffer;

  /// No description provided for @soMslOnly.
  ///
  /// In en, this message translates to:
  /// **'MSL products'**
  String get soMslOnly;

  /// No description provided for @soNonMsl.
  ///
  /// In en, this message translates to:
  /// **'Not MSL'**
  String get soNonMsl;

  /// No description provided for @soOfferSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Trade offer'**
  String get soOfferSheetTitle;

  /// No description provided for @soClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get soClose;

  /// No description provided for @soOfferType.
  ///
  /// In en, this message translates to:
  /// **'Offer type'**
  String get soOfferType;

  /// No description provided for @soOfferTypeFree.
  ///
  /// In en, this message translates to:
  /// **'Free goods'**
  String get soOfferTypeFree;

  /// No description provided for @soOfferTypeDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get soOfferTypeDiscount;

  /// No description provided for @soOfferBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get soOfferBuy;

  /// No description provided for @soOfferGetFree.
  ///
  /// In en, this message translates to:
  /// **'Get free'**
  String get soOfferGetFree;

  /// No description provided for @soOfferRepeats.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get soOfferRepeats;

  /// No description provided for @soOfferRepeatsBody.
  ///
  /// In en, this message translates to:
  /// **'For every {qty} {pack}'**
  String soOfferRepeatsBody(Object qty, Object pack);

  /// No description provided for @soOfferDiscountLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get soOfferDiscountLabel;

  /// No description provided for @soOfferMinQty.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get soOfferMinQty;

  /// No description provided for @soOfferInOrder.
  ///
  /// In en, this message translates to:
  /// **'In this order'**
  String get soOfferInOrder;

  /// No description provided for @soOfferNotInCart.
  ///
  /// In en, this message translates to:
  /// **'Add this product to the order to get the offer.'**
  String get soOfferNotInCart;

  /// No description provided for @soOfferEarned.
  ///
  /// In en, this message translates to:
  /// **'This order gets {qty} {pack} free.'**
  String soOfferEarned(Object qty, Object pack);

  /// No description provided for @soOfferNeedMore.
  ///
  /// In en, this message translates to:
  /// **'Add {qty} {pack} more to get the offer.'**
  String soOfferNeedMore(Object qty, Object pack);

  /// No description provided for @soOfferSaving.
  ///
  /// In en, this message translates to:
  /// **'This order saves {amount} on this product.'**
  String soOfferSaving(Object amount);

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Outlet orders, offers and stock'**
  String get splashTagline;

  /// No description provided for @loginFeatureOffers.
  ///
  /// In en, this message translates to:
  /// **'Trade offers'**
  String get loginFeatureOffers;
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
