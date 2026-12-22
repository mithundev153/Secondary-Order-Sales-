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
  /// **'GBSERP'**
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

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgotPassword;

  /// No description provided for @loginPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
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
  /// **'Enter your credentials to access the portal'**
  String get loginSubtitle;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginTitle;

  /// No description provided for @loginUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter ID'**
  String get loginUsernameHint;

  /// No description provided for @loginUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Employee ID'**
  String get loginUsernameLabel;

  /// No description provided for @loginUsernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your employee ID'**
  String get loginUsernameRequired;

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

  /// No description provided for @quickLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get quickLanguage;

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

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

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

  /// No description provided for @drawerSalesOrder.
  ///
  /// In en, this message translates to:
  /// **'Sales order'**
  String get drawerSalesOrder;

  /// No description provided for @salesNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New sales order'**
  String get salesNewTitle;

  /// No description provided for @salesNewHint.
  ///
  /// In en, this message translates to:
  /// **'Create an order for a customer'**
  String get salesNewHint;

  /// No description provided for @salesOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'My sales orders'**
  String get salesOrdersTitle;

  /// No description provided for @salesOrdersHint.
  ///
  /// In en, this message translates to:
  /// **'Every order and its approval'**
  String get salesOrdersHint;

  /// No description provided for @salesOrdersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} orders'**
  String salesOrdersCount(Object count);

  /// No description provided for @salesOrdersFound.
  ///
  /// In en, this message translates to:
  /// **'{count} orders'**
  String salesOrdersFound(Object count);

  /// No description provided for @salesOrdersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by order number or customer'**
  String get salesOrdersSearchHint;

  /// No description provided for @salesNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders here yet'**
  String get salesNoOrders;

  /// No description provided for @salesSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No orders match \"{search}\"'**
  String salesSearchNoResults(Object search);

  /// No description provided for @salesNoMoreOrders.
  ///
  /// In en, this message translates to:
  /// **'No more orders'**
  String get salesNoMoreOrders;

  /// No description provided for @salesStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get salesStatus;

  /// No description provided for @salesFromDate.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get salesFromDate;

  /// No description provided for @salesToDate.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get salesToDate;

  /// No description provided for @salesStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get salesStatusDraft;

  /// No description provided for @salesStatusApproval.
  ///
  /// In en, this message translates to:
  /// **'Sales Approval'**
  String get salesStatusApproval;

  /// No description provided for @salesStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get salesStatusApproved;

  /// No description provided for @salesStatusZonalApproval.
  ///
  /// In en, this message translates to:
  /// **'Zonal Approval'**
  String get salesStatusZonalApproval;

  /// No description provided for @salesDaStatus.
  ///
  /// In en, this message translates to:
  /// **'DA status'**
  String get salesDaStatus;

  /// No description provided for @salesDaSubmitted.
  ///
  /// In en, this message translates to:
  /// **'DA submitted'**
  String get salesDaSubmitted;

  /// No description provided for @salesDaApproved.
  ///
  /// In en, this message translates to:
  /// **'DA approved'**
  String get salesDaApproved;

  /// No description provided for @salesInvoiceStatus.
  ///
  /// In en, this message translates to:
  /// **'Invoice status'**
  String get salesInvoiceStatus;

  /// No description provided for @salesNothingToInvoice.
  ///
  /// In en, this message translates to:
  /// **'Nothing to invoice'**
  String get salesNothingToInvoice;

  /// No description provided for @salesToInvoice.
  ///
  /// In en, this message translates to:
  /// **'To invoice'**
  String get salesToInvoice;

  /// No description provided for @salesFullyInvoiced.
  ///
  /// In en, this message translates to:
  /// **'Fully invoiced'**
  String get salesFullyInvoiced;

  /// No description provided for @salesPiReference.
  ///
  /// In en, this message translates to:
  /// **'PI Ref. No.'**
  String get salesPiReference;

  /// No description provided for @salesApprovalDate.
  ///
  /// In en, this message translates to:
  /// **'Approval date'**
  String get salesApprovalDate;

  /// No description provided for @salesStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get salesStatusCancelled;

  /// No description provided for @salesSavedOnPhoneShort.
  ///
  /// In en, this message translates to:
  /// **'Saved on phone'**
  String get salesSavedOnPhoneShort;

  /// No description provided for @salesPickCustomer.
  ///
  /// In en, this message translates to:
  /// **'Pick a customer'**
  String get salesPickCustomer;

  /// No description provided for @salesPickCustomerFirst.
  ///
  /// In en, this message translates to:
  /// **'Pick the customer first'**
  String get salesPickCustomerFirst;

  /// No description provided for @salesCustomerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search customer by name or code'**
  String get salesCustomerSearchHint;

  /// No description provided for @salesNoCustomers.
  ///
  /// In en, this message translates to:
  /// **'No customers found'**
  String get salesNoCustomers;

  /// No description provided for @salesLimitMeta.
  ///
  /// In en, this message translates to:
  /// **'Credit limit {amount}'**
  String salesLimitMeta(Object amount);

  /// No description provided for @salesOverLimit.
  ///
  /// In en, this message translates to:
  /// **'Balance is over the credit limit.'**
  String get salesOverLimit;

  /// No description provided for @salesBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get salesBalance;

  /// No description provided for @salesCreditLimit.
  ///
  /// In en, this message translates to:
  /// **'Credit limit'**
  String get salesCreditLimit;

  /// No description provided for @salesCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get salesCustomer;

  /// No description provided for @salesOrderInfo.
  ///
  /// In en, this message translates to:
  /// **'Order info'**
  String get salesOrderInfo;

  /// No description provided for @salesChannel.
  ///
  /// In en, this message translates to:
  /// **'Sales channel'**
  String get salesChannel;

  /// No description provided for @salesType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get salesType;

  /// No description provided for @salesPricelist.
  ///
  /// In en, this message translates to:
  /// **'Pricelist'**
  String get salesPricelist;

  /// No description provided for @salesPaymentTerms.
  ///
  /// In en, this message translates to:
  /// **'Payment terms'**
  String get salesPaymentTerms;

  /// No description provided for @salesRegionType.
  ///
  /// In en, this message translates to:
  /// **'Region type'**
  String get salesRegionType;

  /// No description provided for @salesRegionLocal.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get salesRegionLocal;

  /// No description provided for @salesRegionForeign.
  ///
  /// In en, this message translates to:
  /// **'Foreign'**
  String get salesRegionForeign;

  /// No description provided for @salesVatApplicable.
  ///
  /// In en, this message translates to:
  /// **'Is VAT applicable'**
  String get salesVatApplicable;

  /// No description provided for @salesVat.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get salesVat;

  /// No description provided for @salesNonVat.
  ///
  /// In en, this message translates to:
  /// **'Non VAT'**
  String get salesNonVat;

  /// No description provided for @salesBondedApplicable.
  ///
  /// In en, this message translates to:
  /// **'Is bonded applicable'**
  String get salesBondedApplicable;

  /// No description provided for @salesBonded.
  ///
  /// In en, this message translates to:
  /// **'Bonded'**
  String get salesBonded;

  /// No description provided for @salesNonBonded.
  ///
  /// In en, this message translates to:
  /// **'Non Bonded'**
  String get salesNonBonded;

  /// No description provided for @salesDemoSo.
  ///
  /// In en, this message translates to:
  /// **'Demo SO'**
  String get salesDemoSo;

  /// No description provided for @salesDemoSoHint.
  ///
  /// In en, this message translates to:
  /// **'A sample order, not for sale'**
  String get salesDemoSoHint;

  /// No description provided for @salesDemoNote.
  ///
  /// In en, this message translates to:
  /// **'This is a demo SO.'**
  String get salesDemoNote;

  /// No description provided for @salesDeliveryInfo.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get salesDeliveryInfo;

  /// No description provided for @salesInvoiceAddress.
  ///
  /// In en, this message translates to:
  /// **'Invoice address'**
  String get salesInvoiceAddress;

  /// No description provided for @salesDeliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery address'**
  String get salesDeliveryAddress;

  /// No description provided for @salesDeliveryMode.
  ///
  /// In en, this message translates to:
  /// **'Delivery mode'**
  String get salesDeliveryMode;

  /// No description provided for @salesOperatingUnit.
  ///
  /// In en, this message translates to:
  /// **'Operating unit'**
  String get salesOperatingUnit;

  /// No description provided for @salesExpiration.
  ///
  /// In en, this message translates to:
  /// **'Expiration'**
  String get salesExpiration;

  /// No description provided for @salesPoReference.
  ///
  /// In en, this message translates to:
  /// **'PO / Reference'**
  String get salesPoReference;

  /// No description provided for @salesPoDate.
  ///
  /// In en, this message translates to:
  /// **'PO date'**
  String get salesPoDate;

  /// No description provided for @salesPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get salesPickDate;

  /// No description provided for @salesOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get salesOptional;

  /// No description provided for @salesOrderLines.
  ///
  /// In en, this message translates to:
  /// **'Order lines'**
  String get salesOrderLines;

  /// No description provided for @salesProductCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product} other{{count} products}}'**
  String salesProductCount(int count);

  /// No description provided for @salesNoLines.
  ///
  /// In en, this message translates to:
  /// **'No products yet. Add the first one.'**
  String get salesNoLines;

  /// No description provided for @salesAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get salesAddProduct;

  /// No description provided for @salesProductSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search product by name or code'**
  String get salesProductSearchHint;

  /// No description provided for @salesNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get salesNoProducts;

  /// No description provided for @salesAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get salesAdded;

  /// No description provided for @salesNoListPrice.
  ///
  /// In en, this message translates to:
  /// **'No price'**
  String get salesNoListPrice;

  /// No description provided for @salesBelowList.
  ///
  /// In en, this message translates to:
  /// **'Below list {price}'**
  String salesBelowList(Object price);

  /// No description provided for @salesNoListPriceNote.
  ///
  /// In en, this message translates to:
  /// **'No price on this pricelist — the price you set needs acceptance.'**
  String get salesNoListPriceNote;

  /// No description provided for @salesBelowListNote.
  ///
  /// In en, this message translates to:
  /// **'Below the list price {price} — needs acceptance.'**
  String salesBelowListNote(Object price);

  /// No description provided for @salesListPriceNote.
  ///
  /// In en, this message translates to:
  /// **'List price {price}'**
  String salesListPriceNote(Object price);

  /// No description provided for @salesQty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get salesQty;

  /// No description provided for @salesUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get salesUnitPrice;

  /// No description provided for @salesPackingUnit.
  ///
  /// In en, this message translates to:
  /// **'Packing unit'**
  String get salesPackingUnit;

  /// No description provided for @salesPacks.
  ///
  /// In en, this message translates to:
  /// **'packs'**
  String get salesPacks;

  /// No description provided for @salesPacksCount.
  ///
  /// In en, this message translates to:
  /// **'= {qty} × {pack}'**
  String salesPacksCount(Object qty, Object pack);

  /// No description provided for @salesCommissionPercent.
  ///
  /// In en, this message translates to:
  /// **'Commission %'**
  String get salesCommissionPercent;

  /// No description provided for @salesCommissionUnit.
  ///
  /// In en, this message translates to:
  /// **'Commission / unit'**
  String get salesCommissionUnit;

  /// No description provided for @salesDiscAmount.
  ///
  /// In en, this message translates to:
  /// **'Disc. amount'**
  String get salesDiscAmount;

  /// No description provided for @salesFinalDisc.
  ///
  /// In en, this message translates to:
  /// **'Final disc.'**
  String get salesFinalDisc;

  /// No description provided for @salesLineSummary.
  ///
  /// In en, this message translates to:
  /// **'This line'**
  String get salesLineSummary;

  /// No description provided for @salesGross.
  ///
  /// In en, this message translates to:
  /// **'Gross'**
  String get salesGross;

  /// No description provided for @salesDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get salesDiscount;

  /// No description provided for @salesCommission.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get salesCommission;

  /// No description provided for @salesCommissionNote.
  ///
  /// In en, this message translates to:
  /// **'Paid to the agent, not in the total'**
  String get salesCommissionNote;

  /// No description provided for @salesCommissionTag.
  ///
  /// In en, this message translates to:
  /// **'Commission {amount}'**
  String salesCommissionTag(Object amount);

  /// No description provided for @salesDiscountTag.
  ///
  /// In en, this message translates to:
  /// **'Disc. {amount}'**
  String salesDiscountTag(Object amount);

  /// No description provided for @salesSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get salesSubtotal;

  /// No description provided for @salesAddToOrder.
  ///
  /// In en, this message translates to:
  /// **'Add to order'**
  String get salesAddToOrder;

  /// No description provided for @salesSaveLine.
  ///
  /// In en, this message translates to:
  /// **'Save line'**
  String get salesSaveLine;

  /// No description provided for @salesRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get salesRemove;

  /// No description provided for @salesClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get salesClose;

  /// No description provided for @salesEnterQty.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity.'**
  String get salesEnterQty;

  /// No description provided for @salesEnterPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter a unit price for every product.'**
  String get salesEnterPrice;

  /// No description provided for @salesDiscountTooHigh.
  ///
  /// In en, this message translates to:
  /// **'The discount is more than the line.'**
  String get salesDiscountTooHigh;

  /// No description provided for @salesNeedLines.
  ///
  /// In en, this message translates to:
  /// **'Add at least one product.'**
  String get salesNeedLines;

  /// No description provided for @salesFillRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose the {field}.'**
  String salesFillRequired(Object field);

  /// No description provided for @salesTotals.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get salesTotals;

  /// No description provided for @salesTaxable.
  ///
  /// In en, this message translates to:
  /// **'Total taxable amount (excl. VAT)'**
  String get salesTaxable;

  /// No description provided for @salesTaxableShort.
  ///
  /// In en, this message translates to:
  /// **'Taxable'**
  String get salesTaxableShort;

  /// No description provided for @salesVatAmount.
  ///
  /// In en, this message translates to:
  /// **'VAT ({rate}%)'**
  String salesVatAmount(Object rate);

  /// No description provided for @salesTotalDue.
  ///
  /// In en, this message translates to:
  /// **'Total amount due'**
  String get salesTotalDue;

  /// No description provided for @salesReviewButton.
  ///
  /// In en, this message translates to:
  /// **'Review order ({amount})'**
  String salesReviewButton(Object amount);

  /// No description provided for @salesLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this order?'**
  String get salesLeaveTitle;

  /// No description provided for @salesLeaveMessage.
  ///
  /// In en, this message translates to:
  /// **'The products you added will be removed.'**
  String get salesLeaveMessage;

  /// No description provided for @salesLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get salesLeaveConfirm;

  /// No description provided for @salesAcceptanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Acceptance needed for {count} cause(s):'**
  String salesAcceptanceTitle(Object count);

  /// No description provided for @salesCauseNoPrice.
  ///
  /// In en, this message translates to:
  /// **'There is no existing price for {product}, but the requested price is {price}.'**
  String salesCauseNoPrice(Object product, Object price);

  /// No description provided for @salesCauseBelowPrice.
  ///
  /// In en, this message translates to:
  /// **'{product}: requested {price} is below the list price {list}.'**
  String salesCauseBelowPrice(Object product, Object price, Object list);

  /// No description provided for @salesCauseCredit.
  ///
  /// In en, this message translates to:
  /// **'Balance with this order {balance} goes over the credit limit {limit}.'**
  String salesCauseCredit(Object balance, Object limit);

  /// No description provided for @salesCausesChip.
  ///
  /// In en, this message translates to:
  /// **'{count} to accept'**
  String salesCausesChip(Object count);

  /// No description provided for @salesNeedsAcceptance.
  ///
  /// In en, this message translates to:
  /// **'Needs acceptance'**
  String get salesNeedsAcceptance;

  /// No description provided for @salesFooterCauses.
  ///
  /// In en, this message translates to:
  /// **'{count} cause(s) will need a manager\'s acceptance.'**
  String salesFooterCauses(Object count);

  /// No description provided for @salesReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review order'**
  String get salesReviewTitle;

  /// No description provided for @salesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get salesEdit;

  /// No description provided for @salesNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get salesNotSaved;

  /// No description provided for @salesOrderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order number'**
  String get salesOrderNumber;

  /// No description provided for @salesOrderDate.
  ///
  /// In en, this message translates to:
  /// **'Order date'**
  String get salesOrderDate;

  /// No description provided for @salesQuotationDate.
  ///
  /// In en, this message translates to:
  /// **'Quotation date'**
  String get salesQuotationDate;

  /// No description provided for @salesCustomerType.
  ///
  /// In en, this message translates to:
  /// **'Customer type'**
  String get salesCustomerType;

  /// No description provided for @salesYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get salesYes;

  /// No description provided for @salesNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get salesNoteTitle;

  /// No description provided for @salesNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Anything the approver should know (optional)'**
  String get salesNoteHint;

  /// No description provided for @salesSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get salesSaveDraft;

  /// No description provided for @salesSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit for approval'**
  String get salesSubmit;

  /// No description provided for @salesSubmitTitle.
  ///
  /// In en, this message translates to:
  /// **'Send for approval?'**
  String get salesSubmitTitle;

  /// No description provided for @salesSubmitMessage.
  ///
  /// In en, this message translates to:
  /// **'The order goes to Sales Approval.'**
  String get salesSubmitMessage;

  /// No description provided for @salesSubmitWithCauses.
  ///
  /// In en, this message translates to:
  /// **'The order goes to Sales Approval. A manager has to accept {count} cause(s).'**
  String salesSubmitWithCauses(Object count);

  /// No description provided for @salesBackToEdit.
  ///
  /// In en, this message translates to:
  /// **'Back to edit'**
  String get salesBackToEdit;

  /// No description provided for @salesSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Sent for approval'**
  String get salesSubmitted;

  /// No description provided for @salesSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Sent for approval'**
  String get salesSentTitle;

  /// No description provided for @salesSentBody.
  ///
  /// In en, this message translates to:
  /// **'A manager will approve it. You\'ll see its status in My sales orders.'**
  String get salesSentBody;

  /// No description provided for @salesDraftSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved as draft'**
  String get salesDraftSavedTitle;

  /// No description provided for @salesDraftBody.
  ///
  /// In en, this message translates to:
  /// **'Open it from My sales orders to send it for approval.'**
  String get salesDraftBody;

  /// No description provided for @salesSavedOnPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone'**
  String get salesSavedOnPhoneTitle;

  /// No description provided for @salesSavedOnPhoneBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline, so it\'s saved on this phone. It goes out by itself when you\'re back online.'**
  String get salesSavedOnPhoneBody;

  /// No description provided for @salesDetailsAfterSync.
  ///
  /// In en, this message translates to:
  /// **'Details open once the order is sent.'**
  String get salesDetailsAfterSync;

  /// No description provided for @salesViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View order details'**
  String get salesViewDetails;

  /// No description provided for @salesBackToDashboard.
  ///
  /// In en, this message translates to:
  /// **'Back to dashboard'**
  String get salesBackToDashboard;

  /// No description provided for @salesAnotherOrder.
  ///
  /// In en, this message translates to:
  /// **'Another order'**
  String get salesAnotherOrder;

  /// No description provided for @salesQtyTotal.
  ///
  /// In en, this message translates to:
  /// **'Qty {qty}'**
  String salesQtyTotal(Object qty);

  /// No description provided for @salesDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales order'**
  String get salesDetailTitle;

  /// No description provided for @salesCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this order?'**
  String get salesCancelTitle;

  /// No description provided for @salesCancelMessage.
  ///
  /// In en, this message translates to:
  /// **'{number} will be cancelled.'**
  String salesCancelMessage(Object number);

  /// No description provided for @salesCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get salesCancelConfirm;

  /// No description provided for @salesCancelShort.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get salesCancelShort;

  /// No description provided for @salesKeepOrder.
  ///
  /// In en, this message translates to:
  /// **'Keep order'**
  String get salesKeepOrder;

  /// No description provided for @salesCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get salesCancelled;

  /// No description provided for @salesDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get salesDelivered;

  /// No description provided for @salesInvoiced.
  ///
  /// In en, this message translates to:
  /// **'Invoiced'**
  String get salesInvoiced;

  /// No description provided for @salesDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get salesDocuments;

  /// No description provided for @salesInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get salesInvoices;

  /// No description provided for @salesCustomerContacts.
  ///
  /// In en, this message translates to:
  /// **'Customer contacts'**
  String get salesCustomerContacts;

  /// No description provided for @salesContactPerson.
  ///
  /// In en, this message translates to:
  /// **'Contact person'**
  String get salesContactPerson;

  /// No description provided for @salesPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get salesPhone;

  /// No description provided for @salesDashMonthValue.
  ///
  /// In en, this message translates to:
  /// **'Sales in {month}'**
  String salesDashMonthValue(Object month);

  /// No description provided for @salesDashOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get salesDashOrders;

  /// No description provided for @salesDashCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get salesDashCustomers;

  /// No description provided for @salesDashTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get salesDashTrendTitle;

  /// No description provided for @salesDashTrendBody.
  ///
  /// In en, this message translates to:
  /// **'Sales per month (drafts and cancelled left out)'**
  String get salesDashTrendBody;

  /// No description provided for @loginRoleTag.
  ///
  /// In en, this message translates to:
  /// **'Sales officer'**
  String get loginRoleTag;

  /// No description provided for @loginToApp.
  ///
  /// In en, this message translates to:
  /// **'Log in to {app}'**
  String loginToApp(Object app);

  /// No description provided for @loginAccessHelp.
  ///
  /// In en, this message translates to:
  /// **'Contact your manager if you cannot access your account or need device authorization.'**
  String get loginAccessHelp;

  /// No description provided for @loginNeedHelp.
  ///
  /// In en, this message translates to:
  /// **'Need help?'**
  String get loginNeedHelp;

  /// No description provided for @loginContactIt.
  ///
  /// In en, this message translates to:
  /// **'Contact IT Support'**
  String get loginContactIt;

  /// No description provided for @loginItSupportInfo.
  ///
  /// In en, this message translates to:
  /// **'Please contact your IT support team.'**
  String get loginItSupportInfo;

  /// No description provided for @salesDashAvgOrder.
  ///
  /// In en, this message translates to:
  /// **'Avg. order'**
  String get salesDashAvgOrder;

  /// No description provided for @salesDashWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get salesDashWeekTitle;

  /// No description provided for @salesDashWeekBody.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days · {amount} in all'**
  String salesDashWeekBody(Object amount);

  /// No description provided for @salesDashToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get salesDashToday;

  /// No description provided for @salesDashTopCustomersTitle.
  ///
  /// In en, this message translates to:
  /// **'Top customers'**
  String get salesDashTopCustomersTitle;

  /// No description provided for @salesDashTopCustomersBody.
  ///
  /// In en, this message translates to:
  /// **'This month, by sales'**
  String get salesDashTopCustomersBody;

  /// No description provided for @salesDashNoSalesYet.
  ///
  /// In en, this message translates to:
  /// **'No sales yet this month.'**
  String get salesDashNoSalesYet;

  /// No description provided for @salesDashOrderCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 order} other{{count} orders}}'**
  String salesDashOrderCount(int count);

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String notificationsUnread(Object count);

  /// No description provided for @notificationsBellLabel.
  ///
  /// In en, this message translates to:
  /// **'Notifications, {count} unread'**
  String notificationsBellLabel(Object count);

  /// No description provided for @notificationsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notificationsToday;

  /// No description provided for @notificationsEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notificationsEarlier;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Updates on your sales orders show up here.'**
  String get notificationsEmptyBody;

  /// No description provided for @notificationsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notificationsAll;

  /// No description provided for @notificationsUnreadTab.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notificationsUnreadTab;

  /// No description provided for @notificationsAllReadTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get notificationsAllReadTitle;

  /// No description provided for @notificationsAllReadBody.
  ///
  /// In en, this message translates to:
  /// **'No unread notifications.'**
  String get notificationsAllReadBody;

  /// No description provided for @notificationsJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get notificationsJustNow;

  /// No description provided for @notificationsMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String notificationsMinutesAgo(Object count);

  /// No description provided for @notifyApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Order approved'**
  String get notifyApprovedTitle;

  /// No description provided for @notifyApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'{number} for {customer} is approved.'**
  String notifyApprovedBody(Object number, Object customer);

  /// No description provided for @notifyCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get notifyCancelledTitle;

  /// No description provided for @notifyCancelledBody.
  ///
  /// In en, this message translates to:
  /// **'{number} for {customer} was cancelled.'**
  String notifyCancelledBody(Object number, Object customer);

  /// No description provided for @notifyZonalTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for zonal approval'**
  String get notifyZonalTitle;

  /// No description provided for @notifyZonalBody.
  ///
  /// In en, this message translates to:
  /// **'{number} for {customer} passed sales approval and is with the zone now.'**
  String notifyZonalBody(Object number, Object customer);

  /// No description provided for @notifyDeliveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery approved'**
  String get notifyDeliveryTitle;

  /// No description provided for @notifyDeliveryBody.
  ///
  /// In en, this message translates to:
  /// **'{number} for {customer} is cleared for delivery.'**
  String notifyDeliveryBody(Object number, Object customer);

  /// No description provided for @notifyAcceptanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs acceptance'**
  String get notifyAcceptanceTitle;

  /// No description provided for @notifyAcceptanceBody.
  ///
  /// In en, this message translates to:
  /// **'{number} has {count} cause(s) waiting for a manager\'s acceptance.'**
  String notifyAcceptanceBody(Object number, Object count);

  /// No description provided for @salesOverLimitShort.
  ///
  /// In en, this message translates to:
  /// **'Over limit'**
  String get salesOverLimitShort;

  /// No description provided for @passwordForgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get passwordForgotTitle;

  /// No description provided for @passwordForgotBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your login or email. Odoo will email you a link to set a new password.'**
  String get passwordForgotBody;

  /// No description provided for @passwordSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get passwordSendCode;

  /// No description provided for @passwordStepId.
  ///
  /// In en, this message translates to:
  /// **'Your ID'**
  String get passwordStepId;

  /// No description provided for @passwordStepCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get passwordStepCode;

  /// No description provided for @passwordStepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get passwordStepDone;

  /// No description provided for @passwordCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to {destination}. Enter it with your new password.'**
  String passwordCodeSentTo(Object destination);

  /// No description provided for @passwordCodeSentGeneric.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to the phone or email on your account. Enter it with your new password.'**
  String get passwordCodeSentGeneric;

  /// No description provided for @passwordCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get passwordCodeLabel;

  /// No description provided for @passwordCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the {length}-digit code.'**
  String passwordCodeRequired(Object length);

  /// No description provided for @passwordResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get passwordResendCode;

  /// No description provided for @passwordResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String passwordResendIn(Object seconds);

  /// No description provided for @passwordUseAnotherId.
  ///
  /// In en, this message translates to:
  /// **'Use another ID'**
  String get passwordUseAnotherId;

  /// No description provided for @passwordNewLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get passwordNewLabel;

  /// No description provided for @passwordNewRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a new password'**
  String get passwordNewRequired;

  /// No description provided for @passwordConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get passwordConfirmLabel;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match'**
  String get passwordMismatch;

  /// No description provided for @passwordRules.
  ///
  /// In en, this message translates to:
  /// **'At least {min} characters, with a letter and a number'**
  String passwordRules(Object min);

  /// No description provided for @passwordResetButton.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get passwordResetButton;

  /// No description provided for @passwordResetDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Password reset'**
  String get passwordResetDoneTitle;

  /// No description provided for @passwordResetDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your new password.'**
  String get passwordResetDoneBody;

  /// No description provided for @passwordBackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get passwordBackToSignIn;

  /// No description provided for @passwordChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get passwordChangeTitle;

  /// No description provided for @passwordChangeHint.
  ///
  /// In en, this message translates to:
  /// **'Set a new password for your account'**
  String get passwordChangeHint;

  /// No description provided for @passwordChangeBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password, then the new one.'**
  String get passwordChangeBody;

  /// No description provided for @passwordCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get passwordCurrentLabel;

  /// No description provided for @passwordCurrentRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get passwordCurrentRequired;

  /// No description provided for @passwordSameAsCurrent.
  ///
  /// In en, this message translates to:
  /// **'The new password must be different'**
  String get passwordSameAsCurrent;

  /// No description provided for @passwordChangeButton.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get passwordChangeButton;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get passwordChanged;

  /// No description provided for @passwordCurrentWrong.
  ///
  /// In en, this message translates to:
  /// **'The current password is wrong'**
  String get passwordCurrentWrong;

  /// No description provided for @passwordResetLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get passwordResetLinkTitle;

  /// No description provided for @passwordResetLinkBody.
  ///
  /// In en, this message translates to:
  /// **'We emailed a link to {destination}. Open it to set a new password, then sign in here.'**
  String passwordResetLinkBody(Object destination);

  /// No description provided for @passwordResetLinkBodyGeneric.
  ///
  /// In en, this message translates to:
  /// **'We emailed you a link. Open it to set a new password, then sign in here.'**
  String get passwordResetLinkBodyGeneric;

  /// No description provided for @profileWorkTitle.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get profileWorkTitle;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profileMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get profileMobile;

  /// No description provided for @profileCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get profileCompany;

  /// No description provided for @profileSalesTeam.
  ///
  /// In en, this message translates to:
  /// **'Sales team'**
  String get profileSalesTeam;

  /// No description provided for @profileFunctionalUnits.
  ///
  /// In en, this message translates to:
  /// **'Functional units'**
  String get profileFunctionalUnits;

  /// No description provided for @profileOperatingUnits.
  ///
  /// In en, this message translates to:
  /// **'Operating units'**
  String get profileOperatingUnits;

  /// No description provided for @profileJobTitle.
  ///
  /// In en, this message translates to:
  /// **'Job title'**
  String get profileJobTitle;

  /// No description provided for @profileEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEditTitle;

  /// No description provided for @profileEditHint.
  ///
  /// In en, this message translates to:
  /// **'Email and phone numbers'**
  String get profileEditHint;

  /// No description provided for @profileEditBody.
  ///
  /// In en, this message translates to:
  /// **'These are saved to your Odoo account. Your name and role are set by the admin.'**
  String get profileEditBody;

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get profileSave;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @profileEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get profileEmailInvalid;

  /// No description provided for @profilePhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get profilePhoneInvalid;

  /// No description provided for @profileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your profile'**
  String get profileLoadFailed;

  /// No description provided for @profileTapToRetry.
  ///
  /// In en, this message translates to:
  /// **'Tap to try again'**
  String get profileTapToRetry;

  /// No description provided for @roleSalesperson.
  ///
  /// In en, this message translates to:
  /// **'Salesperson'**
  String get roleSalesperson;

  /// No description provided for @roleTeamLead.
  ///
  /// In en, this message translates to:
  /// **'Sales Team Lead'**
  String get roleTeamLead;

  /// No description provided for @roleSalesManager.
  ///
  /// In en, this message translates to:
  /// **'Sales Manager'**
  String get roleSalesManager;

  /// No description provided for @roleZonalManager.
  ///
  /// In en, this message translates to:
  /// **'Zonal Manager'**
  String get roleZonalManager;

  /// No description provided for @roleDivisionalManager.
  ///
  /// In en, this message translates to:
  /// **'Divisional Manager'**
  String get roleDivisionalManager;

  /// No description provided for @profileMobileInvalid.
  ///
  /// In en, this message translates to:
  /// **'A mobile is 11 digits starting with 01, e.g. 01712345678 (+880 in front is fine)'**
  String get profileMobileInvalid;

  /// No description provided for @profilePhoneOrMobile.
  ///
  /// In en, this message translates to:
  /// **'Phone / Mobile'**
  String get profilePhoneOrMobile;

  /// No description provided for @profilePhoneHelper.
  ///
  /// In en, this message translates to:
  /// **'Office or land phone with area code, e.g. 02-9123456'**
  String get profilePhoneHelper;

  /// No description provided for @profilePhoneOnlyHelper.
  ///
  /// In en, this message translates to:
  /// **'Your mobile (01712345678) or a land phone with area code (02-9123456)'**
  String get profilePhoneOnlyHelper;

  /// No description provided for @profileMobileHelper.
  ///
  /// In en, this message translates to:
  /// **'Bangladesh mobile: 01 + 9 digits. Saved as +8801712345678'**
  String get profileMobileHelper;

  /// No description provided for @profileNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Odoo didn\'t keep the change. Ask the admin to check your contact in Odoo.'**
  String get profileNotSaved;

  /// No description provided for @salesOfflineFormTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline — you can still order'**
  String get salesOfflineFormTitle;

  /// No description provided for @salesOfflineFormBody.
  ///
  /// In en, this message translates to:
  /// **'This order is saved on this phone and goes to Odoo by itself when you\'re back online. Until then it shows in Orders as \"Saved on phone\".'**
  String get salesOfflineFormBody;

  /// No description provided for @syncHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How offline orders work'**
  String get syncHowTitle;

  /// No description provided for @syncHowOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No internet? Keep selling'**
  String get syncHowOfflineTitle;

  /// No description provided for @syncHowOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'New orders are saved on this phone. In Orders they show at the top as \"Saved on phone\".'**
  String get syncHowOfflineBody;

  /// No description provided for @syncHowOnlineTitle.
  ///
  /// In en, this message translates to:
  /// **'Back online, they go by themselves'**
  String get syncHowOnlineTitle;

  /// No description provided for @syncHowOnlineBody.
  ///
  /// In en, this message translates to:
  /// **'Orders are sent when the internet comes back, when you open the app, and every 15 minutes. Tap Sync now to send them at once.'**
  String get syncHowOnlineBody;

  /// No description provided for @syncHowFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync? Tap the order'**
  String get syncHowFailedTitle;

  /// No description provided for @syncHowFailedBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll see Odoo\'s reason. Fix it (or ask your manager), then tap Try again — or Discard it.'**
  String get syncHowFailedBody;

  /// No description provided for @syncOrderFor.
  ///
  /// In en, this message translates to:
  /// **'New order · {customer}'**
  String syncOrderFor(String customer);

  /// No description provided for @offlineDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline data'**
  String get offlineDataTitle;

  /// No description provided for @offlineDataBody.
  ///
  /// In en, this message translates to:
  /// **'What the app keeps on this phone to work without internet. It updates by itself when you\'re online.'**
  String get offlineDataBody;

  /// No description provided for @offlineDataNever.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded yet'**
  String get offlineDataNever;

  /// No description provided for @offlineDataLast.
  ///
  /// In en, this message translates to:
  /// **'Downloaded {date}, {time}'**
  String offlineDataLast(String date, String time);

  /// No description provided for @offlineDataDownload.
  ///
  /// In en, this message translates to:
  /// **'Download now'**
  String get offlineDataDownload;

  /// No description provided for @offlineDataDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get offlineDataDownloading;

  /// No description provided for @offlineDataPreparing.
  ///
  /// In en, this message translates to:
  /// **'Getting ready for offline'**
  String get offlineDataPreparing;

  /// No description provided for @offlineDataProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String offlineDataProgress(int done, int total);

  /// No description provided for @offlineDataReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to work offline'**
  String get offlineDataReady;

  /// No description provided for @offlineDataFailed.
  ///
  /// In en, this message translates to:
  /// **'Some data couldn\'t download. It will try again when you\'re online.'**
  String get offlineDataFailed;

  /// No description provided for @offlineStepChoices.
  ///
  /// In en, this message translates to:
  /// **'Order form choices'**
  String get offlineStepChoices;

  /// No description provided for @offlineStepCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get offlineStepCustomers;

  /// No description provided for @offlineStepProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get offlineStepProducts;

  /// No description provided for @offlineStepOrders.
  ///
  /// In en, this message translates to:
  /// **'Your orders'**
  String get offlineStepOrders;

  /// No description provided for @offlineStepDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get offlineStepDashboard;

  /// No description provided for @offlineStepNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get offlineStepNotifications;

  /// No description provided for @offlineStepProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get offlineStepProfile;

  /// No description provided for @offlineStepCount.
  ///
  /// In en, this message translates to:
  /// **'{count} saved'**
  String offlineStepCount(int count);

  /// No description provided for @notifyDraftTitle.
  ///
  /// In en, this message translates to:
  /// **'Order saved in Odoo'**
  String get notifyDraftTitle;

  /// No description provided for @notifyDraftBody.
  ///
  /// In en, this message translates to:
  /// **'{number} for {customer} is a draft. Open it to submit for approval.'**
  String notifyDraftBody(Object number, Object customer);

  /// No description provided for @notifySubmittedTitle.
  ///
  /// In en, this message translates to:
  /// **'Sent for approval'**
  String get notifySubmittedTitle;

  /// No description provided for @notifySubmittedBody.
  ///
  /// In en, this message translates to:
  /// **'{number} for {customer} is waiting for sales approval.'**
  String notifySubmittedBody(Object number, Object customer);

  /// No description provided for @salesDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get salesDownloadPdf;

  /// No description provided for @salesPdfSaved.
  ///
  /// In en, this message translates to:
  /// **'PDF saved on this phone'**
  String get salesPdfSaved;

  /// No description provided for @salesPdfSavedAt.
  ///
  /// In en, this message translates to:
  /// **'PDF saved. No app on this phone opens PDFs — it\'s at {path}'**
  String salesPdfSavedAt(String path);

  /// No description provided for @offlineDataUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the Odoo server (internet off, or not on the office network). The app uses what\'s saved on this phone and tries again by itself.'**
  String get offlineDataUnreachable;

  /// No description provided for @salesAfterOrder.
  ///
  /// In en, this message translates to:
  /// **'After this order'**
  String get salesAfterOrder;

  /// No description provided for @salesCheckingCredit.
  ///
  /// In en, this message translates to:
  /// **'Checking credit with Odoo…'**
  String get salesCheckingCredit;

  /// No description provided for @salesWillCrossLimit.
  ///
  /// In en, this message translates to:
  /// **'This order goes {amount} over the credit limit — it will need approval.'**
  String salesWillCrossLimit(String amount);

  /// No description provided for @salesChannelsForCustomer.
  ///
  /// In en, this message translates to:
  /// **'Only the channels of this customer\'s functional units'**
  String get salesChannelsForCustomer;

  /// No description provided for @salesAttachments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get salesAttachments;

  /// No description provided for @salesAttachmentsHint.
  ///
  /// In en, this message translates to:
  /// **'Add the customer\'s PO or other papers (photo or PDF). Retail orders need at least one.'**
  String get salesAttachmentsHint;

  /// No description provided for @salesTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get salesTakePhoto;

  /// No description provided for @salesChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get salesChooseFile;

  /// No description provided for @salesOrderAgain.
  ///
  /// In en, this message translates to:
  /// **'Order again'**
  String get salesOrderAgain;

  /// No description provided for @salesDeliveryStatus.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get salesDeliveryStatus;

  /// No description provided for @salesDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Delivery orders'**
  String get salesDeliveries;

  /// No description provided for @salesAmountInvoiced.
  ///
  /// In en, this message translates to:
  /// **'Billed'**
  String get salesAmountInvoiced;

  /// No description provided for @salesAmountToInvoice.
  ///
  /// In en, this message translates to:
  /// **'Still to bill'**
  String get salesAmountToInvoice;

  /// No description provided for @salesPaymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get salesPaymentStatus;

  /// No description provided for @salesPaymentPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid in full'**
  String get salesPaymentPaid;

  /// No description provided for @salesPaymentPartial.
  ///
  /// In en, this message translates to:
  /// **'Partly paid'**
  String get salesPaymentPartial;

  /// No description provided for @salesPaymentNotPaid.
  ///
  /// In en, this message translates to:
  /// **'Not paid'**
  String get salesPaymentNotPaid;

  /// No description provided for @salesAmountPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get salesAmountPaid;

  /// No description provided for @salesAmountDue.
  ///
  /// In en, this message translates to:
  /// **'Payment due'**
  String get salesAmountDue;

  /// No description provided for @reportShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get reportShare;

  /// No description provided for @salesDraftResumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue your order?'**
  String get salesDraftResumeTitle;

  /// No description provided for @salesDraftResumeMessage.
  ///
  /// In en, this message translates to:
  /// **'You were making an order for {customer} ({count} products), {when}. Pick up where you left off?'**
  String salesDraftResumeMessage(String customer, int count, String when);

  /// No description provided for @salesDraftContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get salesDraftContinue;

  /// No description provided for @salesDraftDiscard.
  ///
  /// In en, this message translates to:
  /// **'Start new'**
  String get salesDraftDiscard;

  /// No description provided for @customerRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer requests'**
  String get customerRequestsTitle;

  /// No description provided for @customerRequestsDrawerHint.
  ///
  /// In en, this message translates to:
  /// **'Ask for a new customer, see approvals'**
  String get customerRequestsDrawerHint;

  /// No description provided for @customerRequestsHint.
  ///
  /// In en, this message translates to:
  /// **'New customers you asked for. An admin checks each one in Odoo; once approved you can order for them.'**
  String get customerRequestsHint;

  /// No description provided for @customerRequestsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No requests yet'**
  String get customerRequestsEmpty;

  /// No description provided for @customerRequestsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Customer not in the list? Send their details and an admin will add them.'**
  String get customerRequestsEmptyHint;

  /// No description provided for @customerRequestNew.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get customerRequestNew;

  /// No description provided for @customerRequestFromOrder.
  ///
  /// In en, this message translates to:
  /// **'Customer not in the list? Request a new one'**
  String get customerRequestFromOrder;

  /// No description provided for @customerRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get customerRequestTitle;

  /// No description provided for @customerRequestHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'Fill in the shop\'s details and send. An admin checks them in Odoo and approves; then the customer appears in your list. Works offline too.'**
  String get customerRequestHowItWorks;

  /// No description provided for @customerRequestAbout.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customerRequestAbout;

  /// No description provided for @customerRequestName.
  ///
  /// In en, this message translates to:
  /// **'Shop / company name'**
  String get customerRequestName;

  /// No description provided for @customerRequestNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Rahim Traders'**
  String get customerRequestNameHint;

  /// No description provided for @customerRequestNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the shop or company name (at least 3 letters)'**
  String get customerRequestNameRequired;

  /// No description provided for @customerRequestContact.
  ///
  /// In en, this message translates to:
  /// **'Contact person'**
  String get customerRequestContact;

  /// No description provided for @customerRequestType.
  ///
  /// In en, this message translates to:
  /// **'Customer type'**
  String get customerRequestType;

  /// No description provided for @customerRequestUnits.
  ///
  /// In en, this message translates to:
  /// **'Functional units (what they buy)'**
  String get customerRequestUnits;

  /// No description provided for @customerRequestContactCard.
  ///
  /// In en, this message translates to:
  /// **'Contact and address'**
  String get customerRequestContactCard;

  /// No description provided for @customerRequestMobileRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a mobile number'**
  String get customerRequestMobileRequired;

  /// No description provided for @customerRequestStreet.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get customerRequestStreet;

  /// No description provided for @customerRequestStreetHint.
  ///
  /// In en, this message translates to:
  /// **'Shop no., road, market'**
  String get customerRequestStreetHint;

  /// No description provided for @customerRequestStreetRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the address'**
  String get customerRequestStreetRequired;

  /// No description provided for @customerRequestCity.
  ///
  /// In en, this message translates to:
  /// **'Area / city'**
  String get customerRequestCity;

  /// No description provided for @customerRequestCityHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Mirpur, Dhaka'**
  String get customerRequestCityHint;

  /// No description provided for @customerRequestCityRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the area or city'**
  String get customerRequestCityRequired;

  /// No description provided for @customerRequestPhoto.
  ///
  /// In en, this message translates to:
  /// **'Shop photo'**
  String get customerRequestPhoto;

  /// No description provided for @customerRequestPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'A photo of the shop front helps the admin check it. Optional.'**
  String get customerRequestPhotoHint;

  /// No description provided for @customerRequestGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get customerRequestGallery;

  /// No description provided for @customerRequestDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get customerRequestDocuments;

  /// No description provided for @customerRequestDocumentsHint.
  ///
  /// In en, this message translates to:
  /// **'Trade licence, NID, TIN or BIN, if you have them. Optional.'**
  String get customerRequestDocumentsHint;

  /// No description provided for @customerRequestNote.
  ///
  /// In en, this message translates to:
  /// **'Note for the admin'**
  String get customerRequestNote;

  /// No description provided for @customerRequestNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Anything the admin should know (credit asked, route…)'**
  String get customerRequestNoteHint;

  /// No description provided for @customerRequestSend.
  ///
  /// In en, this message translates to:
  /// **'Send for approval'**
  String get customerRequestSend;

  /// No description provided for @customerRequestFix.
  ///
  /// In en, this message translates to:
  /// **'Fix the fields marked in red'**
  String get customerRequestFix;

  /// No description provided for @customerRequestPickUnit.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one functional unit'**
  String get customerRequestPickUnit;

  /// No description provided for @customerRequestPickType.
  ///
  /// In en, this message translates to:
  /// **'Pick the customer type'**
  String get customerRequestPickType;

  /// No description provided for @customerRequestChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for the same customer…'**
  String get customerRequestChecking;

  /// No description provided for @customerRequestSimilarTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer may already exist'**
  String get customerRequestSimilarTitle;

  /// No description provided for @customerRequestSimilarMessage.
  ///
  /// In en, this message translates to:
  /// **'Odoo already has a customer with this name or mobile:\n\n{list}\n\nSend a new request anyway?'**
  String customerRequestSimilarMessage(String list);

  /// No description provided for @customerRequestWaiting.
  ///
  /// In en, this message translates to:
  /// **'waiting for approval'**
  String get customerRequestWaiting;

  /// No description provided for @customerRequestSendAnyway.
  ///
  /// In en, this message translates to:
  /// **'Send anyway'**
  String get customerRequestSendAnyway;

  /// No description provided for @customerRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. An admin will check and approve it.'**
  String get customerRequestSent;

  /// No description provided for @customerRequestOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Saved on the phone. It goes to Odoo as soon as you\'re online.'**
  String get customerRequestOnPhone;

  /// No description provided for @customerRequestStatusOnPhone.
  ///
  /// In en, this message translates to:
  /// **'On phone'**
  String get customerRequestStatusOnPhone;

  /// No description provided for @customerRequestStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get customerRequestStatusPending;

  /// No description provided for @customerRequestStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get customerRequestStatusApproved;

  /// No description provided for @customerRequestStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get customerRequestStatusRejected;

  /// No description provided for @syncCustomerFor.
  ///
  /// In en, this message translates to:
  /// **'New customer · {name}'**
  String syncCustomerFor(String name);

  /// No description provided for @customersTitle.
  ///
  /// In en, this message translates to:
  /// **'My customers'**
  String get customersTitle;

  /// No description provided for @customersDrawerHint.
  ///
  /// In en, this message translates to:
  /// **'Your customers, who hasn\'t ordered lately'**
  String get customersDrawerHint;

  /// No description provided for @customersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, code or phone'**
  String get customersSearchHint;

  /// No description provided for @customersAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get customersAll;

  /// No description provided for @customersQuiet30.
  ///
  /// In en, this message translates to:
  /// **'No order 30+ days'**
  String get customersQuiet30;

  /// No description provided for @customersQuiet60.
  ///
  /// In en, this message translates to:
  /// **'No order 60+ days'**
  String get customersQuiet60;

  /// No description provided for @customersNever.
  ///
  /// In en, this message translates to:
  /// **'Never ordered'**
  String get customersNever;

  /// No description provided for @customersNeverOrdered.
  ///
  /// In en, this message translates to:
  /// **'Never ordered'**
  String get customersNeverOrdered;

  /// No description provided for @customersOrderedToday.
  ///
  /// In en, this message translates to:
  /// **'Ordered today'**
  String get customersOrderedToday;

  /// No description provided for @customersLastOrder.
  ///
  /// In en, this message translates to:
  /// **'Last order {days} days ago'**
  String customersLastOrder(int days);

  /// No description provided for @customersOrderCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 order} other{{count} orders}}'**
  String customersOrderCount(int count);

  /// No description provided for @customersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get customersEmpty;

  /// No description provided for @customersAllActive.
  ///
  /// In en, this message translates to:
  /// **'Everyone has ordered lately'**
  String get customersAllActive;

  /// No description provided for @customerCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get customerCall;

  /// No description provided for @customerCallFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the phone app'**
  String get customerCallFailed;

  /// No description provided for @customerMoney.
  ///
  /// In en, this message translates to:
  /// **'Balance and credit'**
  String get customerMoney;

  /// No description provided for @customerAddresses.
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get customerAddresses;

  /// No description provided for @customerRecentOrders.
  ///
  /// In en, this message translates to:
  /// **'Latest orders'**
  String get customerRecentOrders;

  /// No description provided for @approvalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Approvals'**
  String get approvalsTitle;

  /// No description provided for @approvalsDrawerHint.
  ///
  /// In en, this message translates to:
  /// **'Orders waiting for your approval'**
  String get approvalsDrawerHint;

  /// No description provided for @approvalsHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 order is waiting for you. Oldest first.} other{{count} orders are waiting for you. Oldest first.}}'**
  String approvalsHint(int count);

  /// No description provided for @approvalsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to approve'**
  String get approvalsEmpty;

  /// No description provided for @approvalsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Orders you approve in Odoo (as approver, zonal or divisional manager) show here.'**
  String get approvalsEmptyHint;

  /// No description provided for @approvalApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approvalApprove;

  /// No description provided for @approvalReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get approvalReject;

  /// No description provided for @approvalApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve this order?'**
  String get approvalApproveTitle;

  /// No description provided for @approvalApproveMessage.
  ///
  /// In en, this message translates to:
  /// **'{number} moves on to its next step.'**
  String approvalApproveMessage(String number);

  /// No description provided for @approvalApproveWithCauses.
  ///
  /// In en, this message translates to:
  /// **'{number} needs acceptance for {count} reason(s), shown on the order. Approve anyway?'**
  String approvalApproveWithCauses(String number, int count);

  /// No description provided for @approvalApproved.
  ///
  /// In en, this message translates to:
  /// **'Order approved'**
  String get approvalApproved;

  /// No description provided for @approvalRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject this order?'**
  String get approvalRejectTitle;

  /// No description provided for @approvalRejectMessage.
  ///
  /// In en, this message translates to:
  /// **'{number} goes back to the salesperson. Say why, so they can fix it.'**
  String approvalRejectMessage(String number);

  /// No description provided for @approvalRejectReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get approvalRejectReason;

  /// No description provided for @approvalRejected.
  ///
  /// In en, this message translates to:
  /// **'Order rejected'**
  String get approvalRejected;

  /// No description provided for @salesInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock: {amount}'**
  String salesInStock(String amount);

  /// No description provided for @salesOnlyInStock.
  ///
  /// In en, this message translates to:
  /// **'Only {amount} in stock'**
  String salesOnlyInStock(String amount);

  /// No description provided for @salesOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get salesOutOfStock;

  /// No description provided for @salesInStockNote.
  ///
  /// In en, this message translates to:
  /// **'{amount} can be sold from stock now.'**
  String salesInStockNote(String amount);

  /// No description provided for @salesShortOfStockNote.
  ///
  /// In en, this message translates to:
  /// **'Only {amount} in stock. The rest will be delivered when stock arrives; tell the customer.'**
  String salesShortOfStockNote(String amount);

  /// No description provided for @salesOutOfStockNote.
  ///
  /// In en, this message translates to:
  /// **'Out of stock now. You can still order; it is delivered when stock arrives.'**
  String get salesOutOfStockNote;

  /// No description provided for @duesSee.
  ///
  /// In en, this message translates to:
  /// **'See dues'**
  String get duesSee;

  /// No description provided for @duesTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer dues'**
  String get duesTitle;

  /// No description provided for @duesTotal.
  ///
  /// In en, this message translates to:
  /// **'Total due'**
  String get duesTotal;

  /// No description provided for @duesOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get duesOverdue;

  /// No description provided for @duesLastPayment.
  ///
  /// In en, this message translates to:
  /// **'Last payment: {amount} on {date}'**
  String duesLastPayment(String amount, String date);

  /// No description provided for @duesNoPayment.
  ///
  /// In en, this message translates to:
  /// **'No payment found'**
  String get duesNoPayment;

  /// No description provided for @duesNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing due'**
  String get duesNone;

  /// No description provided for @duesNoneHint.
  ///
  /// In en, this message translates to:
  /// **'This customer has no unpaid invoices.'**
  String get duesNoneHint;

  /// No description provided for @duesAging.
  ///
  /// In en, this message translates to:
  /// **'By how late'**
  String get duesAging;

  /// No description provided for @duesNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not due yet'**
  String get duesNotYet;

  /// No description provided for @duesDays30.
  ///
  /// In en, this message translates to:
  /// **'1–30 days late'**
  String get duesDays30;

  /// No description provided for @duesDays60.
  ///
  /// In en, this message translates to:
  /// **'31–60 days late'**
  String get duesDays60;

  /// No description provided for @duesDays90.
  ///
  /// In en, this message translates to:
  /// **'61–90 days late'**
  String get duesDays90;

  /// No description provided for @duesDaysOver90.
  ///
  /// In en, this message translates to:
  /// **'Over 90 days late'**
  String get duesDaysOver90;

  /// No description provided for @duesInvoices.
  ///
  /// In en, this message translates to:
  /// **'Unpaid invoices ({count})'**
  String duesInvoices(int count);

  /// No description provided for @duesDueOn.
  ///
  /// In en, this message translates to:
  /// **'due {date}'**
  String duesDueOn(String date);

  /// No description provided for @duesDaysLate.
  ///
  /// In en, this message translates to:
  /// **'{days} days late'**
  String duesDaysLate(int days);

  /// No description provided for @duesOf.
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String duesOf(String amount);

  /// No description provided for @salesOffersTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 offer for this customer} other{{count} offers for this customer}}'**
  String salesOffersTitle(int count);

  /// No description provided for @salesOfferFree.
  ///
  /// In en, this message translates to:
  /// **'Free product'**
  String get salesOfferFree;

  /// No description provided for @salesOfferDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get salesOfferDiscount;

  /// No description provided for @salesOfferForCustomer.
  ///
  /// In en, this message translates to:
  /// **'For this customer'**
  String get salesOfferForCustomer;

  /// No description provided for @salesOfferUntil.
  ///
  /// In en, this message translates to:
  /// **'until {date}'**
  String salesOfferUntil(String date);

  /// No description provided for @salesOfferApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get salesOfferApplied;

  /// No description provided for @salesOffersHint.
  ///
  /// In en, this message translates to:
  /// **'Add the offer\'s products: Odoo applies the offer and adds its free products when the order is saved.'**
  String get salesOffersHint;

  /// No description provided for @salesMaxDiscount.
  ///
  /// In en, this message translates to:
  /// **'Max discount allowed: {amount}'**
  String salesMaxDiscount(String amount);

  /// No description provided for @salesAutoFromOdoo.
  ///
  /// In en, this message translates to:
  /// **'Filled in from Odoo. Change any field if needed.'**
  String get salesAutoFromOdoo;

  /// No description provided for @salesPriceFirstTitle.
  ///
  /// In en, this message translates to:
  /// **'Unit price first'**
  String get salesPriceFirstTitle;

  /// No description provided for @salesPriceFirstMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter the unit price before the commission. The commission is worked out from the price.'**
  String get salesPriceFirstMessage;

  /// No description provided for @salesOdooSays.
  ///
  /// In en, this message translates to:
  /// **'Odoo'**
  String get salesOdooSays;

  /// No description provided for @salesOfferTag.
  ///
  /// In en, this message translates to:
  /// **'Offer'**
  String get salesOfferTag;

  /// No description provided for @salesOfferFreeRule.
  ///
  /// In en, this message translates to:
  /// **'For each {each}, {gift} free: {product}'**
  String salesOfferFreeRule(String each, String gift, String product);

  /// No description provided for @salesOfferDiscountRule.
  ///
  /// In en, this message translates to:
  /// **'{off} off from {min}'**
  String salesOfferDiscountRule(String off, String min);

  /// No description provided for @salesOfferEarned.
  ///
  /// In en, this message translates to:
  /// **'+{qty} free'**
  String salesOfferEarned(String qty);

  /// No description provided for @salesOfferYouGet.
  ///
  /// In en, this message translates to:
  /// **'this quantity gets {qty} free (added by Odoo on saving)'**
  String salesOfferYouGet(String qty);

  /// No description provided for @salesOfferNeedMore.
  ///
  /// In en, this message translates to:
  /// **'add {qty} more for the offer'**
  String salesOfferNeedMore(String qty);

  /// No description provided for @salesFreeLine.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get salesFreeLine;

  /// No description provided for @salesDocumentsRequired.
  ///
  /// In en, this message translates to:
  /// **'This sales process needs a document (PO, photo…) before the order is sent. Add one under Documents.'**
  String get salesDocumentsRequired;

  /// No description provided for @salesProgramsApplied.
  ///
  /// In en, this message translates to:
  /// **'Trade offers applied'**
  String get salesProgramsApplied;

  /// No description provided for @salesLog.
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get salesLog;

  /// No description provided for @salesLogHint.
  ///
  /// In en, this message translates to:
  /// **'Messages, notes and changes on this order, as on the web.'**
  String get salesLogHint;

  /// No description provided for @salesLogOpen.
  ///
  /// In en, this message translates to:
  /// **'Open log'**
  String get salesLogOpen;

  /// No description provided for @salesLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing in the log yet'**
  String get salesLogEmpty;

  /// No description provided for @salesLogNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get salesLogNote;

  /// No description provided for @salesNoPi.
  ///
  /// In en, this message translates to:
  /// **'This customer has no confirmed proforma invoice (PI). An L/C, TT or contract order needs one: ask for it on the web.'**
  String get salesNoPi;

  /// No description provided for @salesPriceNotApproved.
  ///
  /// In en, this message translates to:
  /// **'Odoo: this unit price is not the approved one; the order will need acceptance.'**
  String get salesPriceNotApproved;

  /// No description provided for @salesCommissionOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Odoo: the commission is outside its allowed range (+/-).'**
  String get salesCommissionOutOfRange;

  /// No description provided for @salesPriceNotApprovedShort.
  ///
  /// In en, this message translates to:
  /// **'Price not approved'**
  String get salesPriceNotApprovedShort;

  /// No description provided for @salesCommissionOutOfRangeShort.
  ///
  /// In en, this message translates to:
  /// **'Commission out of range'**
  String get salesCommissionOutOfRangeShort;

  /// No description provided for @salesOfferDiscountLine.
  ///
  /// In en, this message translates to:
  /// **'Offer discount'**
  String get salesOfferDiscountLine;

  /// No description provided for @salesDaQty.
  ///
  /// In en, this message translates to:
  /// **'DA {qty}'**
  String salesDaQty(String qty);

  /// No description provided for @salesBlockedQty.
  ///
  /// In en, this message translates to:
  /// **'Blocked {qty}'**
  String salesBlockedQty(String qty);

  /// No description provided for @salesPendingSchedule.
  ///
  /// In en, this message translates to:
  /// **'To schedule {qty}'**
  String salesPendingSchedule(String qty);

  /// No description provided for @salesLcReference.
  ///
  /// In en, this message translates to:
  /// **'LC'**
  String get salesLcReference;

  /// No description provided for @salesDiscountButton.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get salesDiscountButton;

  /// No description provided for @salesDiscountLines.
  ///
  /// In en, this message translates to:
  /// **'% on every line'**
  String get salesDiscountLines;

  /// No description provided for @salesDiscountOrder.
  ///
  /// In en, this message translates to:
  /// **'% on the order'**
  String get salesDiscountOrder;

  /// No description provided for @salesDiscountAmount.
  ///
  /// In en, this message translates to:
  /// **'Fixed amount'**
  String get salesDiscountAmount;

  /// No description provided for @salesApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get salesApply;

  /// No description provided for @salesDiscountApplied.
  ///
  /// In en, this message translates to:
  /// **'Discount applied'**
  String get salesDiscountApplied;

  /// No description provided for @salesDocumentsNone.
  ///
  /// In en, this message translates to:
  /// **'No files on this order yet.'**
  String get salesDocumentsNone;

  /// No description provided for @salesDocumentsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a file to open it. Pictures open full screen.'**
  String get salesDocumentsHint;

  /// No description provided for @approvalsNotApprover.
  ///
  /// In en, this message translates to:
  /// **'You approve at no level'**
  String get approvalsNotApprover;

  /// No description provided for @approvalsNotApproverHint.
  ///
  /// In en, this message translates to:
  /// **'In Odoo, your user is not in the approval group of any sales channel level (e.g. Sales Zonal Manager, Head of Sale, Head of Account). Ask the admin to add you to the right group.'**
  String get approvalsNotApproverHint;

  /// No description provided for @approvalsYourLevels.
  ///
  /// In en, this message translates to:
  /// **'You approve at:'**
  String get approvalsYourLevels;

  /// No description provided for @tabCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get tabCustomers;

  /// No description provided for @profileEditShort.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get profileEditShort;

  /// No description provided for @customersTotal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 customer} other{{count} customers}}'**
  String customersTotal(int count);

  /// No description provided for @quickDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get quickDrafts;

  /// No description provided for @quickNewCustomer.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get quickNewCustomer;

  /// No description provided for @filterToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get filterToday;

  /// No description provided for @filterLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get filterLast7Days;

  /// No description provided for @filterThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get filterThisMonth;

  /// No description provided for @filterLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get filterLastMonth;

  /// No description provided for @filterCustomRange.
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get filterCustomRange;

  /// No description provided for @filtersNoneChosen.
  ///
  /// In en, this message translates to:
  /// **'Nothing chosen: showing everything'**
  String get filtersNoneChosen;

  /// No description provided for @filtersChosen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 filter chosen} other{{count} filters chosen}}'**
  String filtersChosen(int count);

  /// No description provided for @filtersReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get filtersReset;

  /// No description provided for @salesSearchResults.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result for \"{query}\"} other{{count} results for \"{query}\"}}'**
  String salesSearchResults(int count, String query);

  /// No description provided for @salesDashLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month {amount}'**
  String salesDashLastMonth(String amount);

  /// No description provided for @salesDashDayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of {days}'**
  String salesDashDayOfMonth(int day, int days);

  /// No description provided for @salesDashLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get salesDashLast7Days;

  /// No description provided for @salesDashShare.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of month'**
  String salesDashShare(int percent);

  /// No description provided for @salesDashRecentOrders.
  ///
  /// In en, this message translates to:
  /// **'Recent orders'**
  String get salesDashRecentOrders;

  /// No description provided for @salesDashMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get salesDashMore;

  /// No description provided for @salesDashNoLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Nothing last month'**
  String get salesDashNoLastMonth;

  /// No description provided for @salesDashFromLastMonth.
  ///
  /// In en, this message translates to:
  /// **'vs last month'**
  String get salesDashFromLastMonth;

  /// No description provided for @salesDashThisMonth.
  ///
  /// In en, this message translates to:
  /// **'this month'**
  String get salesDashThisMonth;

  /// No description provided for @salesDashOrderedThisMonth.
  ///
  /// In en, this message translates to:
  /// **'ordered this month'**
  String get salesDashOrderedThisMonth;

  /// No description provided for @salesDashPerOrder.
  ///
  /// In en, this message translates to:
  /// **'per order'**
  String get salesDashPerOrder;

  /// No description provided for @salesDashTrendShort.
  ///
  /// In en, this message translates to:
  /// **'Approved and waiting orders'**
  String get salesDashTrendShort;

  /// No description provided for @salesDashSalesTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get salesDashSalesTitle;

  /// No description provided for @salesDashWeekShort.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get salesDashWeekShort;

  /// No description provided for @salesDashSixMonthsShort.
  ///
  /// In en, this message translates to:
  /// **'6 mo'**
  String get salesDashSixMonthsShort;

  /// No description provided for @salesDashTotalInDays.
  ///
  /// In en, this message translates to:
  /// **'{amount} in 7 days'**
  String salesDashTotalInDays(String amount);

  /// No description provided for @salesDashTotalInMonths.
  ///
  /// In en, this message translates to:
  /// **'{amount} in 6 months'**
  String salesDashTotalInMonths(String amount);

  /// No description provided for @salesDashBestDay.
  ///
  /// In en, this message translates to:
  /// **'Best day'**
  String get salesDashBestDay;

  /// No description provided for @salesDashNewThisMonth.
  ///
  /// In en, this message translates to:
  /// **'New this month'**
  String get salesDashNewThisMonth;

  /// No description provided for @salesDashMoreCount.
  ///
  /// In en, this message translates to:
  /// **'See all {count}'**
  String salesDashMoreCount(int count);

  /// No description provided for @drawerLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get drawerLanguage;

  /// No description provided for @drawerAllSynced.
  ///
  /// In en, this message translates to:
  /// **'All synced'**
  String get drawerAllSynced;

  /// No description provided for @passwordSendLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get passwordSendLink;

  /// No description provided for @passwordResendEmail.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get passwordResendEmail;

  /// No description provided for @passwordResetNoUser.
  ///
  /// In en, this message translates to:
  /// **'No account with this login or email. Check it and try again.'**
  String get passwordResetNoUser;

  /// No description provided for @passwordResetNoEmail.
  ///
  /// In en, this message translates to:
  /// **'Your account has no email address, so a reset link can\'t be sent. Ask your admin to reset your password.'**
  String get passwordResetNoEmail;

  /// No description provided for @passwordResetMailFailed.
  ///
  /// In en, this message translates to:
  /// **'The server couldn\'t send the email right now. Try again later, or ask your admin.'**
  String get passwordResetMailFailed;

  /// No description provided for @passwordResetUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Password reset is switched off on the server. Ask your admin to reset your password.'**
  String get passwordResetUnavailable;

  /// No description provided for @passwordResetTipSpam.
  ///
  /// In en, this message translates to:
  /// **'Not in your inbox? Look in Spam or Promotions.'**
  String get passwordResetTipSpam;

  /// No description provided for @passwordResetTipNetwork.
  ///
  /// In en, this message translates to:
  /// **'The link opens the company\'s Odoo page: open it where Odoo can be reached (e.g. on the office network).'**
  String get passwordResetTipNetwork;

  /// No description provided for @passwordResetTipExpiry.
  ///
  /// In en, this message translates to:
  /// **'The link works once and for a limited time. If it has expired, send it again.'**
  String get passwordResetTipExpiry;

  /// No description provided for @passwordCurrentHint.
  ///
  /// In en, this message translates to:
  /// **'The password you sign in with now'**
  String get passwordCurrentHint;

  /// No description provided for @passwordNewHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Rahim@2026 (8+ letters and numbers)'**
  String get passwordNewHint;

  /// No description provided for @passwordConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'Type the new password again'**
  String get passwordConfirmHint;

  /// No description provided for @dashApprovalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your approval'**
  String get dashApprovalsTitle;

  /// No description provided for @dashApprovalsLoading.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get dashApprovalsLoading;

  /// No description provided for @dashApprovalsClear.
  ///
  /// In en, this message translates to:
  /// **'All clear: nothing is waiting for you'**
  String get dashApprovalsClear;

  /// No description provided for @dashApprovalsOldest.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{The oldest came in today} =1{The oldest has waited 1 day} other{The oldest has waited {days} days}}'**
  String dashApprovalsOldest(int days);

  /// No description provided for @dashApprovalsSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all {count}'**
  String dashApprovalsSeeAll(int count);

  /// No description provided for @dashApprovalsToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get dashApprovalsToday;

  /// No description provided for @dashApprovalsDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day ago} other{{days} days ago}}'**
  String dashApprovalsDaysAgo(int days);

  /// No description provided for @teamSalesInMonth.
  ///
  /// In en, this message translates to:
  /// **'Team sales in {month}'**
  String teamSalesInMonth(String month);

  /// No description provided for @teamOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Team orders'**
  String get teamOrdersTitle;

  /// No description provided for @teamCustomersTitle.
  ///
  /// In en, this message translates to:
  /// **'Team customers'**
  String get teamCustomersTitle;

  /// No description provided for @teamTitle.
  ///
  /// In en, this message translates to:
  /// **'My team'**
  String get teamTitle;

  /// No description provided for @teamMembers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 salesperson} other{{count} salespeople}}'**
  String teamMembers(int count);

  /// No description provided for @teamActiveThisMonth.
  ///
  /// In en, this message translates to:
  /// **'{count} sold this month'**
  String teamActiveThisMonth(int count);

  /// No description provided for @teamWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting'**
  String teamWaiting(int count);

  /// No description provided for @teamNoSalesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No sales this month yet'**
  String get teamNoSalesThisMonth;

  /// No description provided for @teamAllOrders.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 order in all} other{{count} orders in all}}'**
  String teamAllOrders(int count);

  /// No description provided for @teamEmpty.
  ///
  /// In en, this message translates to:
  /// **'No salespeople in your area yet.'**
  String get teamEmpty;

  /// No description provided for @topSalespeopleTitle.
  ///
  /// In en, this message translates to:
  /// **'Top salespeople'**
  String get topSalespeopleTitle;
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
