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
  String get appName => 'Secondary Sales';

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
  String get loginHeroSubtitle => 'Take orders for your outlets, with trade offers and stock worked out for you.';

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

  @override
  String get drawerPrimaryOrder => 'Primary order';

  @override
  String get poNewTitle => 'New primary order';

  @override
  String get poNewHint => 'Order stock from the company';

  @override
  String get poOrdersTitle => 'My primary orders';

  @override
  String get poOrdersHint => 'Status of what you ordered';

  @override
  String poOrdersCount(Object count) {
    return '$count orders';
  }

  @override
  String get poStepPick => 'Step 1 of 2 · Pick products';

  @override
  String get poStepReview => 'Step 2 of 2 · Review and submit';

  @override
  String get poSearchHint => 'Search by name or code';

  @override
  String get poNoProducts => 'No products found';

  @override
  String get poNoProductsBody => 'Try another category or search.';

  @override
  String poMrp(Object price) {
    return 'MRP $price';
  }

  @override
  String get poNoPrice => 'No price';

  @override
  String poPerPack(Object pack) {
    return 'per $pack';
  }

  @override
  String get poEnterQty => 'Quantity';

  @override
  String poCartSummary(Object lines, Object qty) {
    return '$lines products · $qty qty';
  }

  @override
  String get poReviewButton => 'Review';

  @override
  String get poLeaveTitle => 'Leave this order?';

  @override
  String get poLeaveMessage => 'The products you picked will be removed.';

  @override
  String get poLeaveConfirm => 'Leave';

  @override
  String get poReviewTitle => 'Review order';

  @override
  String get poNetPayable => 'Net payable';

  @override
  String get poFigureLines => 'Products';

  @override
  String get poFigureQty => 'Total quantity';

  @override
  String poUnpricedNote(Object count) {
    return '$count products have no distributor price and count as ৳0.';
  }

  @override
  String get poLinesTitle => 'Order lines';

  @override
  String get poAddMore => 'Add more';

  @override
  String get poRemove => 'Remove';

  @override
  String get poTotalsTitle => 'Totals';

  @override
  String get poSubtotal => 'Subtotal';

  @override
  String get poRounding => 'Rounding';

  @override
  String get poNoteTitle => 'Note';

  @override
  String get poNoteHint => 'Anything the company should know (optional)';

  @override
  String get poApprovalHint => 'After you submit, the order goes to the company for approval.';

  @override
  String get poSubmit => 'Submit order';

  @override
  String get poConfirmTitle => 'Submit this order?';

  @override
  String poConfirmMessage(Object count, Object total) {
    return '$count products, $total in all. It goes to the company for approval.';
  }

  @override
  String get poConfirmSubmit => 'Submit';

  @override
  String get poBackToEdit => 'Back to edit';

  @override
  String get poSuccessTitle => 'Order submitted';

  @override
  String get poSuccessBody => 'The company will review it. You\'ll see its status in My primary orders.';

  @override
  String get poBackToDashboard => 'Back to dashboard';

  @override
  String get poAllOrders => 'All orders';

  @override
  String get poNoOrders => 'No orders here';

  @override
  String get poNoOrdersBody => 'Orders you submit show up here with their status.';

  @override
  String get poStatusPending => 'Pending approval';

  @override
  String get poStatusApproved => 'Approved';

  @override
  String get poStatusRejected => 'Rejected';

  @override
  String get poStatusReceived => 'Received';

  @override
  String get tabDashboard => 'Dashboard';

  @override
  String get tabOrders => 'Orders';

  @override
  String poDashMonthValue(Object month) {
    return 'Ordered in $month';
  }

  @override
  String get poDashOrdersThisMonth => 'Orders this month';

  @override
  String get poDashOnTheWay => 'Awaiting (pending + approved)';

  @override
  String get poDashStatusTitle => 'Orders by status';

  @override
  String get poDashTrendTitle => 'Last 6 months';

  @override
  String get poDashTrendBody => 'Order value per month (rejected left out)';

  @override
  String get poDashRecentTitle => 'Latest orders';

  @override
  String get poQuickNew => 'New order';

  @override
  String get poQuickOrders => 'Orders';

  @override
  String get poShowAll => 'See all';

  @override
  String get poDetailTitle => 'Order details';

  @override
  String get poTimelineTitle => 'Status';

  @override
  String get poStepSubmitted => 'Submitted';

  @override
  String get poStepWaiting => 'Not yet';

  @override
  String get poReceiveTitle => 'Goods received?';

  @override
  String poReceiveMessage(Object number) {
    return 'Confirm that everything in $number has arrived.';
  }

  @override
  String get poReceiveConfirm => 'Confirm receipt';

  @override
  String get poReceived => 'Order received';

  @override
  String poReceivedQty(Object qty) {
    return 'Received $qty';
  }

  @override
  String get poOrdersSearchHint => 'Search by order number';

  @override
  String get poFilterTitle => 'Filter by status';

  @override
  String get poFilterBody => 'Show only the orders in one status.';

  @override
  String poFilterActive(Object status) {
    return 'Status: $status';
  }

  @override
  String poOrdersFound(Object count) {
    return '$count orders';
  }

  @override
  String get poDashNewBody => 'Pick products, review, submit — it goes to the company for approval.';

  @override
  String get poDashGlanceTitle => 'This month at a glance';

  @override
  String get poDashAverage => 'Average order';

  @override
  String get poDashLargest => 'Largest order';

  @override
  String get poDashReceived => 'Orders received';

  @override
  String get poDashAttentionTitle => 'Needs your attention';

  @override
  String get poDashAttentionClear => 'All clear — nothing waiting on you.';

  @override
  String poDashAttentionCount(Object count) {
    return '$count orders waiting on you';
  }

  @override
  String get poDashToReceive => 'Approved — confirm when the goods arrive';

  @override
  String get poDashRejectedSeeWhy => 'Rejected — see why';

  @override
  String get tabProfile => 'Profile';

  @override
  String get profileOrdersPlaced => 'Orders placed';

  @override
  String get profileAccountTitle => 'Account';

  @override
  String get profileUserId => 'User ID';

  @override
  String get profileAppTitle => 'App';

  @override
  String get profileVersion => 'Version';

  @override
  String get profileServer => 'Server';

  @override
  String get drawerSecondaryOrder => 'Orders';

  @override
  String get soNewTitle => 'Secondary order';

  @override
  String get soNewHint => 'Take an order for an outlet';

  @override
  String get soOrdersTitle => 'My orders';

  @override
  String get soOrdersHint => 'Every order and its status';

  @override
  String soOrdersCount(Object count) {
    return '$count orders';
  }

  @override
  String soOrdersFound(Object count) {
    return '$count orders';
  }

  @override
  String get soOrdersSearchHint => 'Search by order number or outlet';

  @override
  String get soStepOutlet => 'Step 1 of 3 · Outlet';

  @override
  String get soStepProducts => 'Step 2 of 3 · Products';

  @override
  String get soStepReview => 'Step 3 of 3 · Review and submit';

  @override
  String get soOutletSearchHint => 'Search outlet by name, code, owner or market';

  @override
  String get soNoOutlets => 'No outlets found';

  @override
  String get soNoOutletsBody => 'Try another name or code.';

  @override
  String soDue(Object amount) {
    return 'Due $amount';
  }

  @override
  String get soChange => 'Change';

  @override
  String get soOutlet => 'Outlet';

  @override
  String get soProductSearchHint => 'Search by name or code';

  @override
  String get soNoProducts => 'No products found';

  @override
  String get soNoProductsBody => 'Try another category or search.';

  @override
  String soMrp(Object price) {
    return 'MRP $price';
  }

  @override
  String soPerPack(Object pack) {
    return 'per $pack';
  }

  @override
  String get soMsl => 'MSL';

  @override
  String soStock(Object qty, Object pack) {
    return 'Stock $qty $pack';
  }

  @override
  String get soOutOfStock => 'Out of stock';

  @override
  String get soOverStock => 'More than the stock';

  @override
  String soOfferFreeGoods(Object buy, Object free) {
    return 'Buy $buy get $free';
  }

  @override
  String soOfferDiscount(Object percent) {
    return '$percent% off';
  }

  @override
  String soOfferDiscountFrom(Object percent, Object qty) {
    return '$percent% off from $qty';
  }

  @override
  String get soEnterQty => 'Quantity';

  @override
  String soCartSummary(Object lines, Object qty) {
    return '$lines products · $qty qty';
  }

  @override
  String get soReviewButton => 'Review';

  @override
  String get soLeaveTitle => 'Leave this order?';

  @override
  String get soLeaveMessage => 'The products you picked will be removed.';

  @override
  String get soLeaveConfirm => 'Leave';

  @override
  String get soReviewTitle => 'Review order';

  @override
  String get soNetPayable => 'Net payable';

  @override
  String soYouSave(Object amount) {
    return 'You save $amount';
  }

  @override
  String get soFigureLines => 'Products';

  @override
  String get soFigureQty => 'Quantity';

  @override
  String get soFreeItems => 'Free items';

  @override
  String soPieces(Object qty) {
    return '$qty pcs';
  }

  @override
  String soNextOffer(Object amount, Object percent) {
    return 'Add $amount more to get $percent% off the whole order.';
  }

  @override
  String soOverStockNote(Object count) {
    return '$count products ask for more than the stock.';
  }

  @override
  String soOverStockSubmit(Object product) {
    return 'Not enough stock: $product';
  }

  @override
  String get soLinesTitle => 'Order lines';

  @override
  String get soAddMore => 'Add more';

  @override
  String get soRemove => 'Remove';

  @override
  String soFreeGot(Object qty) {
    return '$qty free';
  }

  @override
  String soDiscountGot(Object amount) {
    return '$amount off';
  }

  @override
  String get soPaymentTitle => 'Payment';

  @override
  String get soPaymentCash => 'Cash';

  @override
  String get soPaymentCredit => 'Credit';

  @override
  String soCreditDueNote(Object due) {
    return 'This outlet already owes $due.';
  }

  @override
  String get soDeliveryDate => 'Delivery date';

  @override
  String get soTotalsTitle => 'Totals';

  @override
  String get soGross => 'Gross';

  @override
  String get soProductDiscount => 'Product offers';

  @override
  String soInvoiceDiscount(Object percent) {
    return 'Invoice offer ($percent%)';
  }

  @override
  String get soInvoiceDiscountPlain => 'Invoice offer';

  @override
  String get soDiscountTotal => 'Discount';

  @override
  String get soRounding => 'Rounding';

  @override
  String get soNoteTitle => 'Note';

  @override
  String get soNoteHint => 'Anything the distributor should know (optional)';

  @override
  String get soSubmit => 'Submit order';

  @override
  String get soConfirmTitle => 'Submit this order?';

  @override
  String soConfirmMessage(Object outlet, Object count, Object total) {
    return '$outlet: $count products, $total in all.';
  }

  @override
  String get soConfirmSubmit => 'Submit';

  @override
  String get soBackToEdit => 'Back to edit';

  @override
  String get soSuccessTitle => 'Order placed';

  @override
  String get soSuccessBody => 'The distributor will confirm it. You\'ll see its status in My orders.';

  @override
  String get soSuccessOfflineBody =>
      'You\'re offline, so it\'s saved on this phone. It goes out by itself when you\'re back online.';

  @override
  String get soBackToDashboard => 'Back to dashboard';

  @override
  String get soDetailTitle => 'Order details';

  @override
  String get soTimelineTitle => 'Status';

  @override
  String get soStepWaiting => 'Not yet';

  @override
  String get soCancelTitle => 'Cancel this order?';

  @override
  String soCancelMessage(Object number) {
    return '$number will be cancelled. The distributor won\'t deliver it.';
  }

  @override
  String get soCancelConfirm => 'Cancel order';

  @override
  String get soKeepOrder => 'Keep order';

  @override
  String get soCancelled => 'Order cancelled';

  @override
  String get soAllOrders => 'All orders';

  @override
  String get soNoOrders => 'No orders here';

  @override
  String get soNoOrdersBody => 'Orders you take show up here with their status.';

  @override
  String get soFilterTitle => 'Filter by status';

  @override
  String get soFilterBody => 'Show only the orders in one status.';

  @override
  String soFilterActive(Object status) {
    return 'Status: $status';
  }

  @override
  String get soStatusSaved => 'Saved on phone';

  @override
  String get soStatusPlaced => 'Placed';

  @override
  String get soStatusConfirmed => 'Confirmed';

  @override
  String get soStatusDelivered => 'Delivered';

  @override
  String get soStatusCancelled => 'Cancelled';

  @override
  String soDashMonthValue(Object month) {
    return 'Sales in $month';
  }

  @override
  String get soDashOrdersThisMonth => 'Orders';

  @override
  String get soDashOutlets => 'Outlets';

  @override
  String get soDashOnTheWay => 'Awaiting';

  @override
  String get soDashAttentionTitle => 'Needs your attention';

  @override
  String get soDashAttentionClear => 'All clear — nothing waiting on you.';

  @override
  String soDashAttentionCount(Object count) {
    return '$count orders need you';
  }

  @override
  String get soDashSaved => 'Saved on phone — sends when online';

  @override
  String get soDashToDeliver => 'Confirmed — due for delivery';

  @override
  String get soDashCancelledSeeWhy => 'Cancelled — see why';

  @override
  String get soDashTrendTitle => 'Last 6 months';

  @override
  String get soDashTrendBody => 'Sales per month (cancelled left out)';

  @override
  String get soAddress => 'Address';

  @override
  String get soAnotherOrder => 'Another order';

  @override
  String get soApply => 'Apply';

  @override
  String get soChangeOutlet => 'Change outlet';

  @override
  String get soConfirmedTitle => 'Order confirmed';

  @override
  String get soDueLabel => 'Due';

  @override
  String get soEditItems => 'Edit items';

  @override
  String get soExpDelivery => 'Exp. delivery';

  @override
  String get soFilterInStock => 'In stock only';

  @override
  String get soFilterMsl => 'MSL products only';

  @override
  String get soFilterWithOffer => 'With trade offer';

  @override
  String soFiltersApplied(Object count) {
    return '$count filters';
  }

  @override
  String get soFree => 'Free';

  @override
  String soFreeCount(Object count) {
    return '$count free';
  }

  @override
  String soInDays(Object days) {
    return 'In $days days';
  }

  @override
  String get soItems => 'Items';

  @override
  String get soItemsSubtotal => 'Items subtotal';

  @override
  String get soMarket => 'Market';

  @override
  String get soNoMoreOrders => 'No more orders';

  @override
  String get soNoSelected => 'No products selected yet.';

  @override
  String get soNotSubmitted => 'Not submitted';

  @override
  String get soOfferApplied => 'Trade offer applied';

  @override
  String soOfferBanner(Object amount) {
    return 'Offers save this outlet $amount';
  }

  @override
  String get soOptional => 'Optional';

  @override
  String get soOrderDate => 'Order date';

  @override
  String get soOrderNumber => 'Order number';

  @override
  String get soOrderNumberOnSubmit => 'Given on submit';

  @override
  String get soOrderValue => 'Order value';

  @override
  String get soOrdered => 'Ordered';

  @override
  String get soOutletAndTeam => 'Outlet & team';

  @override
  String get soOutletPhone => 'Outlet phone';

  @override
  String get soOwner => 'Owner';

  @override
  String get soPaymentAndDelivery => 'Payment & delivery';

  @override
  String get soPaymentSummary => 'Payment summary';

  @override
  String get soPickOutlet => 'Pick an outlet';

  @override
  String soProductCount(Object count) {
    return '$count products';
  }

  @override
  String soProductsTab(Object count) {
    return 'Products ($count)';
  }

  @override
  String soQtyTotal(Object qty) {
    return 'Qty $qty';
  }

  @override
  String soReviewOrderBtn(Object amount) {
    return 'Review order ($amount)';
  }

  @override
  String get soSavedOnPhoneTitle => 'Saved on this phone';

  @override
  String soSearchNoResults(Object search) {
    return 'No orders match \"$search\"';
  }

  @override
  String soSelectedTab(Object count) {
    return 'Selected ($count)';
  }

  @override
  String get soSendsWhenOnline => 'Sends when online';

  @override
  String get soTakenBy => 'Taken by';

  @override
  String get soToday => 'Today';

  @override
  String get soTomorrow => 'Tomorrow';

  @override
  String soTp(Object price) {
    return 'TP $price';
  }

  @override
  String soTpPer(Object price, Object pack) {
    return 'TP $price / $pack';
  }

  @override
  String get soViewDetails => 'View order details';

  @override
  String soWorth(Object amount) {
    return 'Worth $amount';
  }

  @override
  String get soDetailsAfterSync => 'Details open once the order is sent.';

  @override
  String get soStatus => 'Status';

  @override
  String get soFromDate => 'From';

  @override
  String get soToDate => 'To';

  @override
  String get soFilterStock => 'Stock';

  @override
  String get soInStock => 'In stock';

  @override
  String get soFilterOffer => 'Trade offer';

  @override
  String get soWithOffer => 'With offer';

  @override
  String get soNoOffer => 'No offer';

  @override
  String get soMslOnly => 'MSL products';

  @override
  String get soNonMsl => 'Not MSL';

  @override
  String get soOfferSheetTitle => 'Trade offer';

  @override
  String get soClose => 'Close';

  @override
  String get soOfferType => 'Offer type';

  @override
  String get soOfferTypeFree => 'Free goods';

  @override
  String get soOfferTypeDiscount => 'Discount';

  @override
  String get soOfferBuy => 'Buy';

  @override
  String get soOfferGetFree => 'Get free';

  @override
  String get soOfferRepeats => 'Repeats';

  @override
  String soOfferRepeatsBody(Object qty, Object pack) {
    return 'For every $qty $pack';
  }

  @override
  String get soOfferDiscountLabel => 'Discount';

  @override
  String get soOfferMinQty => 'From';

  @override
  String get soOfferInOrder => 'In this order';

  @override
  String get soOfferNotInCart => 'Add this product to the order to get the offer.';

  @override
  String soOfferEarned(Object qty, Object pack) {
    return 'This order gets $qty $pack free.';
  }

  @override
  String soOfferNeedMore(Object qty, Object pack) {
    return 'Add $qty $pack more to get the offer.';
  }

  @override
  String soOfferSaving(Object amount) {
    return 'This order saves $amount on this product.';
  }

  @override
  String get splashTagline => 'Outlet orders, offers and stock';

  @override
  String get loginFeatureOffers => 'Trade offers';
}
