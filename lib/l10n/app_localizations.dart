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
