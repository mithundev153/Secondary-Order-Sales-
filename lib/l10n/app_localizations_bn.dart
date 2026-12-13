// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get accountOpen => 'আপনার অ্যাকাউন্ট খুলুন';

  @override
  String get allFilter => 'সব';

  @override
  String get appName => 'GBSERP';

  @override
  String appVersion(Object version) {
    return 'ভার্সন $version';
  }

  @override
  String get applyFilters => 'ফিল্টার প্রয়োগ করুন';

  @override
  String get batchCol => 'ব্যাচ';

  @override
  String batchValue(Object batch) {
    return 'ব্যাচ $batch';
  }

  @override
  String get cancel => 'বাতিল';

  @override
  String get clearFilters => 'ফিল্টার মুছুন';

  @override
  String get dashboardAccountLogin => 'সাইন ইন করা';

  @override
  String get dashboardAccountPhone => 'ফোন';

  @override
  String dashboardPeriodWithDates(Object period, Object dates) {
    return '$period · $dates';
  }

  @override
  String get dashboardSectionErrorTitle => 'লোড করা যায়নি';

  @override
  String get dashboardSectionNotLoaded => 'এই অংশটি লোড হয়নি';

  @override
  String get dashboardSectionOfflineTitle => 'আপনি অফলাইনে আছেন';

  @override
  String get dashboardSectionTryAgain => 'আবার চেষ্টা করুন';

  @override
  String get dashboardStartBody => 'এর কার্ডগুলো ড্যাশবোর্ডে যোগ করুন; এটি একটি প্লেসহোল্ডার।';

  @override
  String get dashboardStartTitle => 'প্রথম ফিচার তৈরি করুন';

  @override
  String get dateRangeLabel => 'তারিখের সীমা';

  @override
  String get discard => 'বাদ দিন';

  @override
  String get distHomeAchieved => 'অর্জিত';

  @override
  String distHomeAchievedOfTodayLabel(Object target) {
    return '$target এর মধ্যে অর্জিত';
  }

  @override
  String distHomeAchievedWithElapsedLabel(Object achieved, Object elapsed) {
    return '$achieved অর্জিত · $elapsed অতিবাহিত';
  }

  @override
  String get distributorLabel => 'ডিস্ট্রিবিউটর';

  @override
  String get emptyBody => 'দেখানোর মতো কিছু হলে এখানে আসবে।';

  @override
  String get emptyTitle => 'এখানে এখনো কিছু নেই';

  @override
  String get enterQuantity => 'পরিমাণ লিখুন';

  @override
  String get errorForbidden => 'এটি দেখার অনুমতি আপনার নেই।';

  @override
  String get errorNoInternet => 'ইন্টারনেট সংযোগ নেই। নেটওয়ার্ক দেখে আবার চেষ্টা করুন।';

  @override
  String get errorNotFound => 'খুঁজে পাওয়া যায়নি।';

  @override
  String get errorServer => 'সার্ভারে সমস্যা হচ্ছে। একটু পরে আবার চেষ্টা করুন।';

  @override
  String get errorSessionExpired => 'আপনার সেশন শেষ হয়েছে। আবার সাইন ইন করুন।';

  @override
  String get errorTimeout => 'সার্ভার সাড়া দিতে বেশি সময় নিচ্ছে। আবার চেষ্টা করুন।';

  @override
  String get errorTitle => 'লোড করা যায়নি';

  @override
  String get errorTooManyRequests => 'অনেকবার চেষ্টা হয়েছে। একটু পরে আবার চেষ্টা করুন।';

  @override
  String get errorWrongCredentials => 'ইউজারনেম বা পাসওয়ার্ড ভুল';

  @override
  String get exitAppDescription => 'আপনি কি নিশ্চিত যে অ্যাপটি বন্ধ করতে চান?';

  @override
  String get exitAppTitle => 'অ্যাপ থেকে বের হবেন?';

  @override
  String get exitButton => 'বের হন';

  @override
  String get filtersTitle => 'ফিল্টার';

  @override
  String get greetingAfternoon => 'শুভ অপরাহ্ন';

  @override
  String get greetingEvening => 'শুভ সন্ধ্যা';

  @override
  String get greetingMorning => 'শুভ সকাল';

  @override
  String get homeAccessEmpty => 'এই অ্যাকাউন্টের সাথে কোনো অনুমতি আসেনি।';

  @override
  String homeAccessSubtitle(Object count) {
    return 'এই অ্যাকাউন্টে $countটি অনুমতি';
  }

  @override
  String get homeAccessTitle => 'আপনার অনুমতি';

  @override
  String get homeFigureAccess => 'অনুমতি';

  @override
  String get homeFigureConnection => 'সংযোগ';

  @override
  String get homeFigureVersion => 'ভার্সন';

  @override
  String get homeHeroBody => 'আপনার কাজের জায়গা তৈরি ও সিঙ্ক করা আছে।';

  @override
  String get homeHeroTitle => 'আজকের জন্য তৈরি?';

  @override
  String get loadMoreFailed => 'আরও লোড করা যায়নি';

  @override
  String get loginButton => 'সাইন ইন';

  @override
  String get loginForgotPassword => 'পাসওয়ার্ড ভুলে গেছেন?';

  @override
  String get loginPasswordHint => 'পাসওয়ার্ড লিখুন';

  @override
  String get loginPasswordLabel => 'পাসওয়ার্ড';

  @override
  String get loginPasswordRequired => 'পাসওয়ার্ড লিখুন';

  @override
  String get loginSecure => 'নিরাপদ সংযোগ';

  @override
  String get loginSubtitle => 'পোর্টালে ঢুকতে আপনার তথ্য দিন';

  @override
  String get loginTitle => 'সাইন ইন';

  @override
  String get loginUsernameHint => 'আইডি লিখুন';

  @override
  String get loginUsernameLabel => 'কর্মী আইডি';

  @override
  String get loginUsernameRequired => 'আপনার কর্মী আইডি লিখুন';

  @override
  String get logout => 'লগ আউট';

  @override
  String get logoutMessage => 'অ্যাপ ব্যবহার করতে আবার সাইন ইন করতে হবে।';

  @override
  String get logoutTitle => 'লগ আউট করবেন?';

  @override
  String maxQuantity(Object quantity, Object unit) {
    return 'সর্বোচ্চ $quantity $unit';
  }

  @override
  String get needHelpContactManager => 'সাহায্য লাগবে? আপনার ম্যানেজারের সাথে যোগাযোগ করুন।';

  @override
  String get offline => 'আপনি অফলাইনে আছেন';

  @override
  String get okay => 'ঠিক আছে';

  @override
  String get online => 'অনলাইন';

  @override
  String orderDetailCallName(Object name) {
    return '$name-কে কল করুন';
  }

  @override
  String orderDetailMrp(Object price) {
    return 'এমআরপি $price';
  }

  @override
  String get orderDetailPaymentSummary => 'পেমেন্টের সারসংক্ষেপ';

  @override
  String get orderDetailRoleSystemAdmin => 'সিস্টেম অ্যাডমিন';

  @override
  String get quickActionsTitle => 'দ্রুত কাজ';

  @override
  String get quickLanguage => 'ভাষা';

  @override
  String get quickLogout => 'লগ আউট';

  @override
  String get quickProfile => 'প্রোফাইল';

  @override
  String get quickUiKit => 'UI কিট';

  @override
  String get recommended => 'প্রস্তাবিত';

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String get retryButton => 'আবার চেষ্টা করুন';

  @override
  String get salesOfficer => 'সেলস অফিসার';

  @override
  String settlementReportCount(Object count) {
    return '$countটি রিপোর্ট';
  }

  @override
  String settlementReportDownloadFailed(Object name) {
    return '$name ডাউনলোড করা যায়নি';
  }

  @override
  String settlementReportDownloadFor(Object name) {
    return '$name ডাউনলোড করুন';
  }

  @override
  String get settlementReportDownloading => 'ডাউনলোড হচ্ছে…';

  @override
  String get settlementReportNoViewer => 'ফাইলটি খোলার মতো কোনো অ্যাপ পাওয়া যায়নি';

  @override
  String settlementReportOpenFor(Object name) {
    return '$name খুলুন';
  }

  @override
  String get settlementReportPdfTag => 'পিডিএফ';

  @override
  String get settlementReportSaved => 'সংরক্ষিত';

  @override
  String get settlementReportTapToDownload => 'ডাউনলোড করতে ট্যাপ করুন';

  @override
  String get settlementReportsClose => 'বন্ধ করুন';

  @override
  String get settlementReportsEmpty => 'এখনো কোনো রিপোর্ট নেই';

  @override
  String get settlementReportsHint => 'ডাউনলোড করতে রিপোর্টে ট্যাপ করুন';

  @override
  String get settlementReportsTitle => 'রিপোর্ট';

  @override
  String get somethingWentWrong => 'কিছু একটা সমস্যা হয়েছে';

  @override
  String get statusOffline => 'অফলাইন';

  @override
  String get statusOnline => 'অনলাইন';

  @override
  String get switchLanguage => 'English';

  @override
  String get switchLanguageHint => 'Switch the app to English';

  @override
  String get uiKitHint => 'সব স্মার্ট উইজেট দেখুন';

  @override
  String get uiKitTitle => 'স্মার্ট UI কিট';

  @override
  String get dashboardAccountRole => 'ভূমিকা';

  @override
  String dashboardWelcome(Object name) {
    return 'স্বাগতম, $name';
  }

  @override
  String get dashboardWelcomeBody => 'আপনি সাইন ইন করেছেন। আপনার ফিচারগুলো এখানে দেখাবে।';

  @override
  String get drawerSettings => 'সেটিংস';

  @override
  String get drawerDeveloper => 'ডেভেলপার';

  @override
  String get logoutHint => 'এই ডিভাইস থেকে সাইন আউট করুন';

  @override
  String get errorOfflineNoData =>
      'আপনি অফলাইনে আছেন, আর এটা এখনো এই ফোনে সেভ হয়নি। একবার ইন্টারনেটে যুক্ত হয়ে লোড করে নিন।';

  @override
  String get homeSummaryEmpty => 'এখনো দেখানোর মতো কিছু নেই।';

  @override
  String get homeSummaryError => 'সারসংক্ষেপ লোড হয়নি';

  @override
  String homeSummarySavedAt(Object time) {
    return 'এই ফোনে সেভ করা · $time';
  }

  @override
  String get homeSummaryTitle => 'সারসংক্ষেপ';

  @override
  String homeSummaryUpdatedAt(Object time) {
    return 'আপডেট $time';
  }

  @override
  String logoutUnsyncedMessage(Object count) {
    return '$countটি পরিবর্তন এখনো সার্ভারে পৌঁছায়নি। লগ আউট করলে এগুলো এই ফোন থেকে মুছে যাবে।';
  }

  @override
  String get offlineBannerBody => 'কাজ চালিয়ে যেতে পারেন। এই ফোনে সেভ করা তথ্য দেখানো হচ্ছে।';

  @override
  String offlineBannerPending(Object count) {
    return '$countটি পরিবর্তন এই ফোনে সেভ আছে। ইন্টারনেট ফিরলে সিঙ্ক হবে।';
  }

  @override
  String get offlineBannerTitle => 'আপনি অফলাইনে আছেন';

  @override
  String syncAttempts(Object count) {
    return '$count বার চেষ্টা';
  }

  @override
  String syncBannerFailed(Object count) {
    return '$countটি পরিবর্তন সিঙ্ক হয়নি';
  }

  @override
  String get syncBannerFailedBody => 'কারণ দেখতে আর আবার চেষ্টা করতে চাপুন।';

  @override
  String syncBannerSyncing(Object count) {
    return '$countটি পরিবর্তন সিঙ্ক হচ্ছে…';
  }

  @override
  String get syncBannerSyncingBody => 'অফলাইনে করা কাজ সার্ভারে পাঠানো হচ্ছে।';

  @override
  String syncChangesTitle(Object count) {
    return 'পরিবর্তন ($count)';
  }

  @override
  String get syncDiscard => 'বাদ দিন';

  @override
  String get syncDiscardMessage => 'এটা কখনো সার্ভারে পৌঁছায়নি, এই ফোন থেকে মুছে যাবে।';

  @override
  String get syncDiscardTitle => 'এই পরিবর্তন বাদ দেবেন?';

  @override
  String get syncDiscarded => 'পরিবর্তন বাদ দেওয়া হয়েছে';

  @override
  String get syncEmptyBody => 'আপনার সব কাজ সার্ভারে আছে। অফলাইনে করা পরিবর্তন সিঙ্ক না হওয়া পর্যন্ত এখানে থাকে।';

  @override
  String get syncEmptyTitle => 'সব আপডেট আছে';

  @override
  String get syncErrorBlocked => 'আগের একটি পরিবর্তন সিঙ্ক হয়নি, সেটার জন্য অপেক্ষা করছে।';

  @override
  String get syncErrorMissingId => 'যে রেকর্ডের সাথে এটা যুক্ত, সেটা সার্ভারে তৈরি হয়নি।';

  @override
  String get syncErrorRejected => 'সার্ভার এই পরিবর্তন গ্রহণ করেনি।';

  @override
  String get syncHintClear => 'সব কিছু সার্ভারে আছে';

  @override
  String syncHintFailed(Object count) {
    return '$countটি সিঙ্ক হয়নি';
  }

  @override
  String syncHintPending(Object count) {
    return '$countটি সিঙ্কের অপেক্ষায়';
  }

  @override
  String syncLastSynced(Object time) {
    return 'শেষ সিঙ্ক $time';
  }

  @override
  String get syncNeverSynced => 'এখনো সিঙ্ক হয়নি';

  @override
  String get syncNow => 'এখনই সিঙ্ক করুন';

  @override
  String get syncOutboxBody => 'এই ফোনে করা পরিবর্তন সার্ভারে না পৌঁছানো পর্যন্ত এখানে থাকে।';

  @override
  String get syncOutboxTitle => 'আউটবক্স';

  @override
  String get syncRetry => 'আবার চেষ্টা করুন';

  @override
  String get syncRetryAll => 'ব্যর্থ সবগুলো আবার চেষ্টা';

  @override
  String get syncRetrying => 'আবার চেষ্টা করা হচ্ছে…';

  @override
  String get syncStatusFailed => 'ব্যর্থ';

  @override
  String get syncStatusSyncing => 'সিঙ্ক হচ্ছে';

  @override
  String get syncStatusWaiting => 'অপেক্ষায়';

  @override
  String get syncTitle => 'সিঙ্ক';

  @override
  String get syncVerbCreate => 'নতুন';

  @override
  String get syncVerbDelete => 'মুছে ফেলা';

  @override
  String get syncVerbUpdate => 'সম্পাদনা';

  @override
  String get syncWaitingForNetwork => 'ইন্টারনেটের অপেক্ষায়';

  @override
  String get socketConnected => 'সংযুক্ত';

  @override
  String get socketConnecting => 'সংযোগ হচ্ছে…';

  @override
  String get socketOff => 'বন্ধ (অফলাইন সাইন ইন বা সাইন আউট)';

  @override
  String get socketReconnecting => 'আবার সংযোগ হচ্ছে…';

  @override
  String get socketTitle => 'লাইভ সংযোগ';

  @override
  String get socketUnauthorized => 'বৈধ সেশনের অপেক্ষায়';

  @override
  String get quickLeave => 'ছুটি';

  @override
  String get leaveApplyTitle => 'ছুটির আবেদন';

  @override
  String get leaveCardBody => 'অফলাইনেও চলে: ফোনে সেভ থাকে, ইন্টারনেট ফিরলে পাঠানো হয়।';

  @override
  String get leaveOnlineHint => 'জমা দিলেই আপনার অনুমোদনকারীর কাছে যাবে।';

  @override
  String get leaveOfflineHint => 'আপনি অফলাইনে: এই ফোনে সেভ থাকবে, পরে নিজে থেকেই পাঠানো হবে।';

  @override
  String get leaveTypeLabel => 'ছুটির ধরন';

  @override
  String get leaveTypeHint => 'ধরন বেছে নিন';

  @override
  String get leaveTypeIdLabel => 'ছুটির ধরনের আইডি';

  @override
  String get leaveTypesFailed => 'ছুটির ধরন লোড হয়নি। ধরনের আইডি লিখুন, বা আবার চেষ্টা করুন।';

  @override
  String get leaveTypeRequired => 'ছুটির ধরন বেছে নিন';

  @override
  String get leaveDatesLabel => 'তারিখ';

  @override
  String get leaveDatesHint => 'শুরু – শেষ';

  @override
  String get leaveDatesRequired => 'তারিখ বেছে নিন';

  @override
  String get leaveDatesInvalid => 'শেষ তারিখ শুরুর আগে হতে পারে না';

  @override
  String leaveDaysValue(Object count) {
    return '$count দিন';
  }

  @override
  String get leaveReasonLabel => 'কারণ';

  @override
  String get leaveReasonHint => 'কেন ছুটি দরকার';

  @override
  String get leaveReasonRequired => 'কারণ লিখুন';

  @override
  String get leaveNotesLabel => 'নোট';

  @override
  String get leaveEmergencyLabel => 'জরুরি যোগাযোগ';

  @override
  String get leaveEmergencyHint => 'ফোন নম্বর';

  @override
  String get leaveSubmit => 'জমা দিন';

  @override
  String get leaveSaveOffline => 'সেভ করুন — অনলাইনে গেলে যাবে';

  @override
  String get leaveSent => 'ছুটির আবেদন জমা হয়েছে';

  @override
  String get leaveQueued => 'এই ফোনে সেভ হয়েছে। অনলাইনে গেলে পাঠানো হবে।';

  @override
  String get leaveMyTitle => 'আমার ছুটি';

  @override
  String get leaveWaitingTitle => 'এই ফোনে আছে';

  @override
  String get leaveEmptyTitle => 'এখনো কোনো ছুটির আবেদন নেই';

  @override
  String get leaveEmptyBody => 'আপনার আবেদন আর তার অবস্থা এখানে দেখাবে।';

  @override
  String get leaveStatusPending => 'অপেক্ষমাণ';

  @override
  String get leaveStatusApproved => 'অনুমোদিত';

  @override
  String get leaveStatusRejected => 'বাতিল করা হয়েছে';

  @override
  String get leaveStatusCancelled => 'বাতিল';

  @override
  String get leaveStatusWaiting => 'এখনো পাঠানো হয়নি';

  @override
  String get leaveStatusFailed => 'গ্রহণ করা হয়নি';

  @override
  String get drawerPrimaryOrder => 'প্রাইমারি অর্ডার';

  @override
  String get poNewTitle => 'নতুন প্রাইমারি অর্ডার';

  @override
  String get poNewHint => 'কোম্পানি থেকে মাল অর্ডার করুন';

  @override
  String get poOrdersTitle => 'আমার প্রাইমারি অর্ডার';

  @override
  String get poOrdersHint => 'অর্ডারের অবস্থা দেখুন';

  @override
  String poOrdersCount(Object count) {
    return '$countটি অর্ডার';
  }

  @override
  String get poStepPick => 'ধাপ ১/২ · পণ্য বাছাই';

  @override
  String get poStepReview => 'ধাপ ২/২ · দেখে জমা দিন';

  @override
  String get poSearchHint => 'নাম বা কোড দিয়ে খুঁজুন';

  @override
  String get poNoProducts => 'কোনো পণ্য পাওয়া যায়নি';

  @override
  String get poNoProductsBody => 'অন্য ক্যাটাগরি বা খোঁজ চেষ্টা করুন।';

  @override
  String poMrp(Object price) {
    return 'এমআরপি $price';
  }

  @override
  String get poNoPrice => 'দাম নেই';

  @override
  String poPerPack(Object pack) {
    return 'প্রতি $pack';
  }

  @override
  String get poEnterQty => 'পরিমাণ';

  @override
  String poCartSummary(Object lines, Object qty) {
    return '$linesটি পণ্য · $qty পরিমাণ';
  }

  @override
  String get poReviewButton => 'দেখুন';

  @override
  String get poLeaveTitle => 'অর্ডার ছেড়ে যাবেন?';

  @override
  String get poLeaveMessage => 'বাছাই করা পণ্যগুলো মুছে যাবে।';

  @override
  String get poLeaveConfirm => 'ছেড়ে যান';

  @override
  String get poReviewTitle => 'অর্ডার যাচাই';

  @override
  String get poNetPayable => 'মোট প্রদেয়';

  @override
  String get poFigureLines => 'পণ্য';

  @override
  String get poFigureQty => 'মোট পরিমাণ';

  @override
  String poUnpricedNote(Object count) {
    return '$countটি পণ্যের ডিস্ট্রিবিউটর দাম নেই, ৳০ ধরা হয়েছে।';
  }

  @override
  String get poLinesTitle => 'অর্ডারের পণ্য';

  @override
  String get poAddMore => 'আরও যোগ করুন';

  @override
  String get poRemove => 'সরান';

  @override
  String get poTotalsTitle => 'হিসাব';

  @override
  String get poSubtotal => 'সাবটোটাল';

  @override
  String get poRounding => 'রাউন্ডিং';

  @override
  String get poNoteTitle => 'নোট';

  @override
  String get poNoteHint => 'কোম্পানিকে কিছু জানাতে চাইলে লিখুন (ঐচ্ছিক)';

  @override
  String get poApprovalHint => 'জমা দেওয়ার পর অর্ডারটি কোম্পানির অনুমোদনে যাবে।';

  @override
  String get poSubmit => 'অর্ডার জমা দিন';

  @override
  String get poConfirmTitle => 'অর্ডারটি জমা দেবেন?';

  @override
  String poConfirmMessage(Object count, Object total) {
    return '$countটি পণ্য, মোট $total। এটি কোম্পানির অনুমোদনে যাবে।';
  }

  @override
  String get poConfirmSubmit => 'জমা দিন';

  @override
  String get poBackToEdit => 'ফিরে গিয়ে বদলান';

  @override
  String get poSuccessTitle => 'অর্ডার জমা হয়েছে';

  @override
  String get poSuccessBody => 'কোম্পানি এটি দেখবে। আমার প্রাইমারি অর্ডারে এর অবস্থা দেখতে পাবেন।';

  @override
  String get poBackToDashboard => 'ড্যাশবোর্ডে ফিরুন';

  @override
  String get poAllOrders => 'সব অর্ডার';

  @override
  String get poNoOrders => 'এখানে কোনো অর্ডার নেই';

  @override
  String get poNoOrdersBody => 'জমা দেওয়া অর্ডার তার অবস্থাসহ এখানে দেখাবে।';

  @override
  String get poStatusPending => 'অনুমোদনের অপেক্ষায়';

  @override
  String get poStatusApproved => 'অনুমোদিত';

  @override
  String get poStatusRejected => 'বাতিল';

  @override
  String get poStatusReceived => 'গ্রহণ করা হয়েছে';

  @override
  String get tabDashboard => 'ড্যাশবোর্ড';

  @override
  String get tabOrders => 'অর্ডার';

  @override
  String poDashMonthValue(Object month) {
    return '$month-এ অর্ডার';
  }

  @override
  String get poDashOrdersThisMonth => 'এ মাসের অর্ডার';

  @override
  String get poDashOnTheWay => 'অপেক্ষমাণ (পেন্ডিং + অনুমোদিত)';

  @override
  String get poDashStatusTitle => 'অবস্থা অনুযায়ী অর্ডার';

  @override
  String get poDashTrendTitle => 'গত ৬ মাস';

  @override
  String get poDashTrendBody => 'প্রতি মাসের অর্ডারের মূল্য (বাতিল বাদে)';

  @override
  String get poDashRecentTitle => 'সাম্প্রতিক অর্ডার';

  @override
  String get poQuickNew => 'নতুন অর্ডার';

  @override
  String get poQuickOrders => 'অর্ডার';

  @override
  String get poShowAll => 'সব দেখুন';

  @override
  String get poDetailTitle => 'অর্ডারের বিস্তারিত';

  @override
  String get poTimelineTitle => 'অবস্থা';

  @override
  String get poStepSubmitted => 'জমা দেওয়া হয়েছে';

  @override
  String get poStepWaiting => 'এখনো হয়নি';

  @override
  String get poReceiveTitle => 'মাল পেয়েছেন?';

  @override
  String poReceiveMessage(Object number) {
    return '$number-এর সব মাল এসেছে কিনা নিশ্চিত করুন।';
  }

  @override
  String get poReceiveConfirm => 'প্রাপ্তি নিশ্চিত করুন';

  @override
  String get poReceived => 'অর্ডার গ্রহণ করা হয়েছে';

  @override
  String poReceivedQty(Object qty) {
    return 'গ্রহণ $qty';
  }

  @override
  String get poOrdersSearchHint => 'অর্ডার নম্বর দিয়ে খুঁজুন';

  @override
  String get poFilterTitle => 'অবস্থা দিয়ে ফিল্টার';

  @override
  String get poFilterBody => 'শুধু একটি অবস্থার অর্ডার দেখান।';

  @override
  String poFilterActive(Object status) {
    return 'অবস্থা: $status';
  }

  @override
  String poOrdersFound(Object count) {
    return '$countটি অর্ডার';
  }

  @override
  String get poDashNewBody => 'পণ্য বাছুন, দেখুন, জমা দিন — কোম্পানির অনুমোদনে যাবে।';

  @override
  String get poDashGlanceTitle => 'এ মাস এক নজরে';

  @override
  String get poDashAverage => 'গড় অর্ডার';

  @override
  String get poDashLargest => 'সবচেয়ে বড় অর্ডার';

  @override
  String get poDashReceived => 'গ্রহণ করা অর্ডার';

  @override
  String get poDashAttentionTitle => 'আপনার মনোযোগ দরকার';

  @override
  String get poDashAttentionClear => 'সব ঠিক আছে — আপনার জন্য কিছু অপেক্ষায় নেই।';

  @override
  String poDashAttentionCount(Object count) {
    return '$countটি অর্ডার আপনার অপেক্ষায়';
  }

  @override
  String get poDashToReceive => 'অনুমোদিত — মাল এলে নিশ্চিত করুন';

  @override
  String get poDashRejectedSeeWhy => 'বাতিল — কারণ দেখুন';

  @override
  String get tabProfile => 'প্রোফাইল';

  @override
  String get profileOrdersPlaced => 'মোট অর্ডার';

  @override
  String get profileAccountTitle => 'অ্যাকাউন্ট';

  @override
  String get profileUserId => 'ইউজার আইডি';

  @override
  String get profileAppTitle => 'অ্যাপ';

  @override
  String get profileVersion => 'ভার্সন';

  @override
  String get profileServer => 'সার্ভার';

  @override
  String get splashTagline => 'সেলস, অর্ডার আর অনুমোদন';

  @override
  String get drawerSalesOrder => 'সেলস অর্ডার';

  @override
  String get salesNewTitle => 'নতুন সেলস অর্ডার';

  @override
  String get salesNewHint => 'কাস্টমারের জন্য অর্ডার তৈরি করুন';

  @override
  String get salesOrdersTitle => 'আমার সেলস অর্ডার';

  @override
  String get salesOrdersHint => 'সব অর্ডার ও তার অনুমোদন';

  @override
  String salesOrdersCount(Object count) {
    return '$countটি অর্ডার';
  }

  @override
  String salesOrdersFound(Object count) {
    return '$countটি অর্ডার';
  }

  @override
  String get salesOrdersSearchHint => 'অর্ডার নম্বর বা কাস্টমার দিয়ে খুঁজুন';

  @override
  String get salesNoOrders => 'এখানে এখনো কোনো অর্ডার নেই';

  @override
  String salesSearchNoResults(Object search) {
    return '\"$search\" এর সাথে কোনো অর্ডার মেলেনি';
  }

  @override
  String get salesNoMoreOrders => 'আর কোনো অর্ডার নেই';

  @override
  String get salesStatus => 'অবস্থা';

  @override
  String get salesFromDate => 'শুরু';

  @override
  String get salesToDate => 'শেষ';

  @override
  String get salesStatusDraft => 'ড্রাফট';

  @override
  String get salesStatusApproval => 'সেলস অনুমোদন';

  @override
  String get salesStatusApproved => 'অনুমোদিত';

  @override
  String get salesStatusZonalApproval => 'জোনাল অনুমোদন';

  @override
  String get salesDaStatus => 'ডিএ স্ট্যাটাস';

  @override
  String get salesDaSubmitted => 'ডিএ জমা হয়েছে';

  @override
  String get salesDaApproved => 'ডিএ অনুমোদিত';

  @override
  String get salesInvoiceStatus => 'ইনভয়েস স্ট্যাটাস';

  @override
  String get salesNothingToInvoice => 'ইনভয়েস করার কিছু নেই';

  @override
  String get salesToInvoice => 'ইনভয়েস বাকি';

  @override
  String get salesFullyInvoiced => 'সম্পূর্ণ ইনভয়েস হয়েছে';

  @override
  String get salesPiReference => 'পিআই রেফ. নং';

  @override
  String get salesApprovalDate => 'অনুমোদনের তারিখ';

  @override
  String get salesStatusCancelled => 'বাতিল';

  @override
  String get salesSavedOnPhoneShort => 'ফোনে সেভ';

  @override
  String get salesPickCustomer => 'কাস্টমার বাছাই করুন';

  @override
  String get salesPickCustomerFirst => 'আগে কাস্টমার বাছাই করুন';

  @override
  String get salesCustomerSearchHint => 'নাম বা কোড দিয়ে কাস্টমার খুঁজুন';

  @override
  String get salesNoCustomers => 'কোনো কাস্টমার পাওয়া যায়নি';

  @override
  String salesLimitMeta(Object amount) {
    return 'ক্রেডিট লিমিট $amount';
  }

  @override
  String get salesOverLimitShort => 'লিমিট পার';

  @override
  String get salesOverLimit => 'ব্যালান্স ক্রেডিট লিমিট পার হয়েছে।';

  @override
  String get salesBalance => 'ব্যালান্স';

  @override
  String get salesCreditLimit => 'ক্রেডিট লিমিট';

  @override
  String get salesCustomer => 'কাস্টমার';

  @override
  String get salesChange => 'বদলান';

  @override
  String get salesOrderInfo => 'অর্ডারের তথ্য';

  @override
  String get salesChannel => 'সেলস চ্যানেল';

  @override
  String get salesType => 'ধরন';

  @override
  String get salesPricelist => 'প্রাইসলিস্ট';

  @override
  String get salesPaymentTerms => 'পেমেন্ট শর্ত';

  @override
  String get salesRegionType => 'অঞ্চলের ধরন';

  @override
  String get salesRegionLocal => 'লোকাল';

  @override
  String get salesRegionForeign => 'ফরেন';

  @override
  String get salesVatApplicable => 'ভ্যাট প্রযোজ্য';

  @override
  String get salesVat => 'ভ্যাট';

  @override
  String get salesNonVat => 'নন ভ্যাট';

  @override
  String get salesBondedApplicable => 'বন্ডেড প্রযোজ্য';

  @override
  String get salesBonded => 'বন্ডেড';

  @override
  String get salesNonBonded => 'নন বন্ডেড';

  @override
  String get salesDemoSo => 'ডেমো SO';

  @override
  String get salesDemoSoHint => 'নমুনা অর্ডার, বিক্রির জন্য নয়';

  @override
  String get salesDemoNote => 'এটি একটি ডেমো SO।';

  @override
  String get salesDeliveryInfo => 'ডেলিভারি';

  @override
  String get salesInvoiceAddress => 'ইনভয়েস ঠিকানা';

  @override
  String get salesDeliveryAddress => 'ডেলিভারি ঠিকানা';

  @override
  String get salesDeliveryMode => 'ডেলিভারি মোড';

  @override
  String get salesOperatingUnit => 'অপারেটিং ইউনিট';

  @override
  String get salesExpiration => 'মেয়াদ শেষ';

  @override
  String get salesPoReference => 'PO / রেফারেন্স';

  @override
  String get salesPoDate => 'PO তারিখ';

  @override
  String get salesPickDate => 'তারিখ বাছাই করুন';

  @override
  String get salesOptional => 'ঐচ্ছিক';

  @override
  String get salesOrderLines => 'অর্ডার লাইন';

  @override
  String salesProductCount(Object count) {
    return '$countটি পণ্য';
  }

  @override
  String get salesNoLines => 'এখনো কোনো পণ্য নেই। প্রথমটি যোগ করুন।';

  @override
  String get salesAddProduct => 'পণ্য যোগ করুন';

  @override
  String get salesProductSearchHint => 'নাম বা কোড দিয়ে পণ্য খুঁজুন';

  @override
  String get salesNoProducts => 'কোনো পণ্য পাওয়া যায়নি';

  @override
  String get salesAdded => 'যোগ হয়েছে';

  @override
  String get salesNoListPrice => 'দাম নেই';

  @override
  String salesBelowList(Object price) {
    return 'লিস্ট $price-এর কম';
  }

  @override
  String get salesNoListPriceNote => 'এই প্রাইসলিস্টে দাম নেই — আপনার দেওয়া দামে অনুমোদন লাগবে।';

  @override
  String salesBelowListNote(Object price) {
    return 'লিস্ট প্রাইস $price-এর কম — অনুমোদন লাগবে।';
  }

  @override
  String salesListPriceNote(Object price) {
    return 'লিস্ট প্রাইস $price';
  }

  @override
  String get salesQty => 'পরিমাণ';

  @override
  String get salesUnitPrice => 'একক দাম';

  @override
  String get salesPackingUnit => 'প্যাকিং ইউনিট';

  @override
  String get salesPacks => 'প্যাক';

  @override
  String salesPacksCount(Object qty, Object pack) {
    return '= $qty × $pack';
  }

  @override
  String get salesCommissionPercent => 'কমিশন %';

  @override
  String get salesCommissionUnit => 'কমিশন / একক';

  @override
  String get salesDiscAmount => 'ছাড়ের পরিমাণ';

  @override
  String get salesFinalDisc => 'ফাইনাল ছাড়';

  @override
  String get salesLineSummary => 'এই লাইন';

  @override
  String get salesGross => 'মোট';

  @override
  String get salesDiscount => 'ছাড়';

  @override
  String get salesCommission => 'কমিশন';

  @override
  String get salesCommissionNote => 'এজেন্টকে দেওয়া, মোটে ধরা নয়';

  @override
  String salesCommissionTag(Object amount) {
    return 'কমিশন $amount';
  }

  @override
  String salesDiscountTag(Object amount) {
    return 'ছাড় $amount';
  }

  @override
  String get salesSubtotal => 'সাবটোটাল';

  @override
  String get salesAddToOrder => 'অর্ডারে যোগ করুন';

  @override
  String get salesSaveLine => 'লাইন সেভ করুন';

  @override
  String get salesRemove => 'সরান';

  @override
  String get salesClose => 'বন্ধ করুন';

  @override
  String get salesEnterQty => 'পরিমাণ লিখুন।';

  @override
  String get salesEnterPrice => 'প্রতিটি পণ্যের একক দাম লিখুন।';

  @override
  String get salesDiscountTooHigh => 'ছাড় লাইনের চেয়ে বেশি।';

  @override
  String get salesNeedLines => 'অন্তত একটি পণ্য যোগ করুন।';

  @override
  String salesFillRequired(Object field) {
    return '$field বাছাই করুন।';
  }

  @override
  String get salesTotals => 'হিসাব';

  @override
  String get salesTaxable => 'মোট করযোগ্য পরিমাণ (ভ্যাট ছাড়া)';

  @override
  String get salesTaxableShort => 'করযোগ্য';

  @override
  String salesVatAmount(Object rate) {
    return 'ভ্যাট ($rate%)';
  }

  @override
  String get salesTotalDue => 'মোট প্রদেয়';

  @override
  String salesReviewButton(Object amount) {
    return 'অর্ডার দেখুন ($amount)';
  }

  @override
  String get salesLeaveTitle => 'অর্ডার ছেড়ে যাবেন?';

  @override
  String get salesLeaveMessage => 'যোগ করা পণ্যগুলো মুছে যাবে।';

  @override
  String get salesLeaveConfirm => 'ছেড়ে যান';

  @override
  String salesAcceptanceTitle(Object count) {
    return '$countটি কারণে অনুমোদন লাগবে:';
  }

  @override
  String salesCauseNoPrice(Object product, Object price) {
    return '$product-এর কোনো দাম নেই, কিন্তু চাওয়া দাম $price।';
  }

  @override
  String salesCauseBelowPrice(Object product, Object price, Object list) {
    return '$product: চাওয়া দাম $price, লিস্ট প্রাইস $list-এর কম।';
  }

  @override
  String salesCauseCredit(Object balance, Object limit) {
    return 'এই অর্ডারসহ ব্যালান্স $balance, ক্রেডিট লিমিট $limit পার হয়।';
  }

  @override
  String salesCausesChip(Object count) {
    return '$countটি অনুমোদন';
  }

  @override
  String get salesNeedsAcceptance => 'অনুমোদন লাগবে';

  @override
  String salesFooterCauses(Object count) {
    return '$countটি কারণে ম্যানেজারের অনুমোদন লাগবে।';
  }

  @override
  String get salesReviewTitle => 'অর্ডার যাচাই';

  @override
  String get salesEdit => 'বদলান';

  @override
  String get salesNotSaved => 'সেভ হয়নি';

  @override
  String get salesOrderNumber => 'অর্ডার নম্বর';

  @override
  String get salesOrderDate => 'অর্ডারের তারিখ';

  @override
  String get salesQuotationDate => 'কোটেশনের তারিখ';

  @override
  String get salesCustomerType => 'কাস্টমারের ধরন';

  @override
  String get salesYes => 'হ্যাঁ';

  @override
  String get salesNoteTitle => 'নোট';

  @override
  String get salesNoteHint => 'অনুমোদনকারীকে কিছু জানাতে চাইলে লিখুন (ঐচ্ছিক)';

  @override
  String get salesSaveDraft => 'ড্রাফট সেভ';

  @override
  String get salesSubmit => 'অনুমোদনে পাঠান';

  @override
  String get salesSubmitTitle => 'অনুমোদনে পাঠাবেন?';

  @override
  String get salesSubmitMessage => 'অর্ডারটি সেলস অনুমোদনে যাবে।';

  @override
  String salesSubmitWithCauses(Object count) {
    return 'অর্ডারটি সেলস অনুমোদনে যাবে। ম্যানেজারকে $countটি কারণ অনুমোদন করতে হবে।';
  }

  @override
  String get salesBackToEdit => 'ফিরে গিয়ে বদলান';

  @override
  String get salesSubmitted => 'অনুমোদনে পাঠানো হয়েছে';

  @override
  String get salesSentTitle => 'অনুমোদনে পাঠানো হয়েছে';

  @override
  String get salesSentBody => 'ম্যানেজার এটি অনুমোদন করবেন। আমার সেলস অর্ডারে অবস্থা দেখতে পাবেন।';

  @override
  String get salesDraftSavedTitle => 'ড্রাফট হিসেবে সেভ হয়েছে';

  @override
  String get salesDraftBody => 'অনুমোদনে পাঠাতে আমার সেলস অর্ডার থেকে খুলুন।';

  @override
  String get salesSavedOnPhoneTitle => 'এই ফোনে সেভ হয়েছে';

  @override
  String get salesSavedOnPhoneBody => 'আপনি অফলাইনে, তাই এটি ফোনে সেভ আছে। ইন্টারনেট ফিরলে নিজেই চলে যাবে।';

  @override
  String get salesDetailsAfterSync => 'অর্ডারটি পাঠানো হলে বিস্তারিত খুলবে।';

  @override
  String get salesViewDetails => 'অর্ডারের বিস্তারিত দেখুন';

  @override
  String get salesBackToDashboard => 'ড্যাশবোর্ডে ফিরুন';

  @override
  String get salesAnotherOrder => 'আরেকটি অর্ডার';

  @override
  String salesQtyTotal(Object qty) {
    return 'পরিমাণ $qty';
  }

  @override
  String get salesDetailTitle => 'সেলস অর্ডার';

  @override
  String get salesCancelTitle => 'অর্ডারটি বাতিল করবেন?';

  @override
  String salesCancelMessage(Object number) {
    return '$number বাতিল হবে।';
  }

  @override
  String get salesCancelConfirm => 'অর্ডার বাতিল';

  @override
  String get salesCancelShort => 'বাতিল';

  @override
  String get salesKeepOrder => 'অর্ডার রাখুন';

  @override
  String get salesCancelled => 'অর্ডার বাতিল হয়েছে';

  @override
  String get salesDelivered => 'ডেলিভারি';

  @override
  String get salesInvoiced => 'ইনভয়েস';

  @override
  String get salesDocuments => 'ডকুমেন্ট';

  @override
  String get salesInvoices => 'ইনভয়েস';

  @override
  String get salesCustomerContacts => 'কাস্টমারের যোগাযোগ';

  @override
  String get salesContactPerson => 'যোগাযোগের ব্যক্তি';

  @override
  String get salesPhone => 'ফোন';

  @override
  String salesDashMonthValue(Object month) {
    return '$month-এর বিক্রি';
  }

  @override
  String get salesDashOrders => 'অর্ডার';

  @override
  String get salesDashCustomers => 'কাস্টমার';

  @override
  String get salesDashTrendTitle => 'গত ৬ মাস';

  @override
  String get salesDashTrendBody => 'প্রতি মাসের বিক্রি (ড্রাফট ও বাতিল বাদে)';

  @override
  String get loginRoleTag => 'সেলস অফিসার';

  @override
  String loginToApp(Object app) {
    return '$app-এ লগ ইন করুন';
  }

  @override
  String get loginAccessHelp =>
      'অ্যাকাউন্টে ঢুকতে না পারলে বা ডিভাইস অনুমোদন লাগলে আপনার ম্যানেজারের সাথে যোগাযোগ করুন।';

  @override
  String get loginNeedHelp => 'সাহায্য লাগবে?';

  @override
  String get loginContactIt => 'আইটি সাপোর্টে যোগাযোগ করুন';

  @override
  String get loginItSupportInfo => 'অনুগ্রহ করে আপনার আইটি সাপোর্ট টিমের সাথে যোগাযোগ করুন।';

  @override
  String get salesDashAvgOrder => 'গড় অর্ডার';

  @override
  String get salesDashWeekTitle => 'এই সপ্তাহ';

  @override
  String salesDashWeekBody(Object amount) {
    return 'গত ৭ দিন · মোট $amount';
  }

  @override
  String get salesDashToday => 'আজ';

  @override
  String get salesDashTopCustomersTitle => 'শীর্ষ কাস্টমার';

  @override
  String get salesDashTopCustomersBody => 'এই মাসে, বিক্রি অনুযায়ী';

  @override
  String get salesDashNoSalesYet => 'এই মাসে এখনো বিক্রি নেই।';

  @override
  String salesDashOrderCount(Object count) {
    return '$countটি অর্ডার';
  }
}
