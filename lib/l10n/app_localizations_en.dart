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
  String get appName => 'GBSERP';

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
  String get loginPasswordHint => 'Enter password';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginPasswordRequired => 'Enter your password';

  @override
  String get loginSecure => 'Secured connection';

  @override
  String get loginSubtitle => 'Enter your credentials to access the portal';

  @override
  String get loginTitle => 'Sign In';

  @override
  String get loginUsernameHint => 'Enter ID';

  @override
  String get loginUsernameLabel => 'Employee ID';

  @override
  String get loginUsernameRequired => 'Enter your employee ID';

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
  String get splashTagline => 'Sales, orders and approvals';

  @override
  String get drawerSalesOrder => 'Sales order';

  @override
  String get salesNewTitle => 'New sales order';

  @override
  String get salesNewHint => 'Create an order for a customer';

  @override
  String get salesOrdersTitle => 'My sales orders';

  @override
  String get salesOrdersHint => 'Every order and its approval';

  @override
  String salesOrdersCount(Object count) {
    return '$count orders';
  }

  @override
  String salesOrdersFound(Object count) {
    return '$count orders';
  }

  @override
  String get salesOrdersSearchHint => 'Search by order number or customer';

  @override
  String get salesNoOrders => 'No orders here yet';

  @override
  String salesSearchNoResults(Object search) {
    return 'No orders match \"$search\"';
  }

  @override
  String get salesNoMoreOrders => 'No more orders';

  @override
  String get salesStatus => 'Status';

  @override
  String get salesFromDate => 'From';

  @override
  String get salesToDate => 'To';

  @override
  String get salesStatusDraft => 'Draft';

  @override
  String get salesStatusApproval => 'Sales Approval';

  @override
  String get salesStatusApproved => 'Approved';

  @override
  String get salesStatusCancelled => 'Cancelled';

  @override
  String get salesSavedOnPhoneShort => 'Saved on phone';

  @override
  String get salesPickCustomer => 'Pick a customer';

  @override
  String get salesCustomerSearchHint => 'Search customer by name or code';

  @override
  String get salesNoCustomers => 'No customers found';

  @override
  String salesLimitMeta(Object amount) {
    return 'Credit limit $amount';
  }

  @override
  String get salesOverLimitShort => 'Over limit';

  @override
  String get salesOverLimit => 'Balance is over the credit limit.';

  @override
  String get salesBalance => 'Balance';

  @override
  String get salesCreditLimit => 'Credit limit';

  @override
  String get salesCustomer => 'Customer';

  @override
  String get salesChange => 'Change';

  @override
  String get salesOrderInfo => 'Order info';

  @override
  String get salesChannel => 'Sales channel';

  @override
  String get salesType => 'Type';

  @override
  String get salesPricelist => 'Pricelist';

  @override
  String get salesPaymentTerms => 'Payment terms';

  @override
  String get salesRegionType => 'Region type';

  @override
  String get salesRegionLocal => 'Local';

  @override
  String get salesRegionForeign => 'Foreign';

  @override
  String get salesVatApplicable => 'Is VAT applicable';

  @override
  String get salesVat => 'VAT';

  @override
  String get salesNonVat => 'Non VAT';

  @override
  String get salesBondedApplicable => 'Is bonded applicable';

  @override
  String get salesBonded => 'Bonded';

  @override
  String get salesNonBonded => 'Non Bonded';

  @override
  String get salesDemoSo => 'Demo SO';

  @override
  String get salesDemoSoHint => 'A sample order, not for sale';

  @override
  String get salesDemoNote => 'This is a demo SO.';

  @override
  String get salesDeliveryInfo => 'Delivery';

  @override
  String get salesInvoiceAddress => 'Invoice address';

  @override
  String get salesDeliveryAddress => 'Delivery address';

  @override
  String get salesDeliveryMode => 'Delivery mode';

  @override
  String get salesOperatingUnit => 'Operating unit';

  @override
  String get salesExpiration => 'Expiration';

  @override
  String get salesPoReference => 'PO / Reference';

  @override
  String get salesPoDate => 'PO date';

  @override
  String get salesPickDate => 'Pick a date';

  @override
  String get salesOptional => 'Optional';

  @override
  String get salesOrderLines => 'Order lines';

  @override
  String salesProductCount(Object count) {
    return '$count products';
  }

  @override
  String get salesNoLines => 'No products yet. Add the first one.';

  @override
  String get salesAddProduct => 'Add product';

  @override
  String get salesProductSearchHint => 'Search product by name or code';

  @override
  String get salesNoProducts => 'No products found';

  @override
  String get salesAdded => 'Added';

  @override
  String get salesNoListPrice => 'No price';

  @override
  String salesBelowList(Object price) {
    return 'Below list $price';
  }

  @override
  String get salesNoListPriceNote => 'No price on this pricelist — the price you set needs acceptance.';

  @override
  String salesBelowListNote(Object price) {
    return 'Below the list price $price — needs acceptance.';
  }

  @override
  String salesListPriceNote(Object price) {
    return 'List price $price';
  }

  @override
  String get salesQty => 'Qty';

  @override
  String get salesUnitPrice => 'Unit price';

  @override
  String get salesPackingUnit => 'Packing unit';

  @override
  String get salesPacks => 'packs';

  @override
  String salesPacksCount(Object qty, Object pack) {
    return '= $qty × $pack';
  }

  @override
  String get salesCommissionPercent => 'Commission %';

  @override
  String get salesCommissionUnit => 'Commission / unit';

  @override
  String get salesDiscAmount => 'Disc. amount';

  @override
  String get salesFinalDisc => 'Final disc.';

  @override
  String get salesLineSummary => 'This line';

  @override
  String get salesGross => 'Gross';

  @override
  String get salesDiscount => 'Discount';

  @override
  String get salesCommission => 'Commission';

  @override
  String get salesCommissionNote => 'Paid to the agent, not in the total';

  @override
  String salesCommissionTag(Object amount) {
    return 'Commission $amount';
  }

  @override
  String salesDiscountTag(Object amount) {
    return 'Disc. $amount';
  }

  @override
  String get salesSubtotal => 'Subtotal';

  @override
  String get salesAddToOrder => 'Add to order';

  @override
  String get salesSaveLine => 'Save line';

  @override
  String get salesRemove => 'Remove';

  @override
  String get salesClose => 'Close';

  @override
  String get salesEnterQty => 'Enter a quantity.';

  @override
  String get salesEnterPrice => 'Enter a unit price for every product.';

  @override
  String get salesDiscountTooHigh => 'The discount is more than the line.';

  @override
  String get salesNeedLines => 'Add at least one product.';

  @override
  String salesFillRequired(Object field) {
    return 'Choose the $field.';
  }

  @override
  String get salesTotals => 'Totals';

  @override
  String get salesTaxable => 'Total taxable amount (excl. VAT)';

  @override
  String get salesTaxableShort => 'Taxable';

  @override
  String salesVatAmount(Object rate) {
    return 'VAT ($rate%)';
  }

  @override
  String get salesTotalDue => 'Total amount due';

  @override
  String salesReviewButton(Object amount) {
    return 'Review order ($amount)';
  }

  @override
  String get salesLeaveTitle => 'Leave this order?';

  @override
  String get salesLeaveMessage => 'The products you added will be removed.';

  @override
  String get salesLeaveConfirm => 'Leave';

  @override
  String salesAcceptanceTitle(Object count) {
    return 'Acceptance needed for $count cause(s):';
  }

  @override
  String salesCauseNoPrice(Object product, Object price) {
    return 'There is no existing price for $product, but the requested price is $price.';
  }

  @override
  String salesCauseBelowPrice(Object product, Object price, Object list) {
    return '$product: requested $price is below the list price $list.';
  }

  @override
  String salesCauseCredit(Object balance, Object limit) {
    return 'Balance with this order $balance goes over the credit limit $limit.';
  }

  @override
  String salesCausesChip(Object count) {
    return '$count to accept';
  }

  @override
  String get salesNeedsAcceptance => 'Needs acceptance';

  @override
  String salesFooterCauses(Object count) {
    return '$count cause(s) will need a manager\'s acceptance.';
  }

  @override
  String get salesReviewTitle => 'Review order';

  @override
  String get salesEdit => 'Edit';

  @override
  String get salesNotSaved => 'Not saved';

  @override
  String get salesOrderNumber => 'Order number';

  @override
  String get salesOrderDate => 'Order date';

  @override
  String get salesQuotationDate => 'Quotation date';

  @override
  String get salesCustomerType => 'Customer type';

  @override
  String get salesYes => 'Yes';

  @override
  String get salesNoteTitle => 'Note';

  @override
  String get salesNoteHint => 'Anything the approver should know (optional)';

  @override
  String get salesSaveDraft => 'Save draft';

  @override
  String get salesSubmit => 'Submit for approval';

  @override
  String get salesSubmitTitle => 'Send for approval?';

  @override
  String get salesSubmitMessage => 'The order goes to Sales Approval.';

  @override
  String salesSubmitWithCauses(Object count) {
    return 'The order goes to Sales Approval. A manager has to accept $count cause(s).';
  }

  @override
  String get salesBackToEdit => 'Back to edit';

  @override
  String get salesSubmitted => 'Sent for approval';

  @override
  String get salesSentTitle => 'Sent for approval';

  @override
  String get salesSentBody => 'A manager will approve it. You\'ll see its status in My sales orders.';

  @override
  String get salesDraftSavedTitle => 'Saved as draft';

  @override
  String get salesDraftBody => 'Open it from My sales orders to send it for approval.';

  @override
  String get salesSavedOnPhoneTitle => 'Saved on this phone';

  @override
  String get salesSavedOnPhoneBody =>
      'You\'re offline, so it\'s saved on this phone. It goes out by itself when you\'re back online.';

  @override
  String get salesDetailsAfterSync => 'Details open once the order is sent.';

  @override
  String get salesViewDetails => 'View order details';

  @override
  String get salesBackToDashboard => 'Back to dashboard';

  @override
  String get salesAnotherOrder => 'Another order';

  @override
  String salesQtyTotal(Object qty) {
    return 'Qty $qty';
  }

  @override
  String get salesDetailTitle => 'Sales order';

  @override
  String get salesCancelTitle => 'Cancel this order?';

  @override
  String salesCancelMessage(Object number) {
    return '$number will be cancelled.';
  }

  @override
  String get salesCancelConfirm => 'Cancel order';

  @override
  String get salesCancelShort => 'Cancel';

  @override
  String get salesKeepOrder => 'Keep order';

  @override
  String get salesCancelled => 'Order cancelled';

  @override
  String get salesDelivered => 'Delivered';

  @override
  String get salesInvoiced => 'Invoiced';

  @override
  String get salesDocuments => 'Documents';

  @override
  String get salesInvoices => 'Invoices';

  @override
  String get salesCustomerContacts => 'Customer contacts';

  @override
  String get salesContactPerson => 'Contact person';

  @override
  String get salesPhone => 'Phone';

  @override
  String salesDashMonthValue(Object month) {
    return 'Sales in $month';
  }

  @override
  String get salesDashOrders => 'Orders';

  @override
  String get salesDashCustomers => 'Customers';

  @override
  String get salesDashTrendTitle => 'Last 6 months';

  @override
  String get salesDashTrendBody => 'Sales per month (drafts and cancelled left out)';

  @override
  String get loginRoleTag => 'Sales officer';

  @override
  String loginToApp(Object app) {
    return 'Log in to $app';
  }

  @override
  String get loginAccessHelp => 'Contact your manager if you cannot access your account or need device authorization.';

  @override
  String get loginNeedHelp => 'Need help?';

  @override
  String get loginContactIt => 'Contact IT Support';

  @override
  String get loginItSupportInfo => 'Please contact your IT support team.';

  @override
  String get salesDashAvgOrder => 'Avg. order';

  @override
  String get salesDashWeekTitle => 'This week';

  @override
  String salesDashWeekBody(Object amount) {
    return 'Last 7 days · $amount in all';
  }

  @override
  String get salesDashToday => 'Today';

  @override
  String get salesDashTopCustomersTitle => 'Top customers';

  @override
  String get salesDashTopCustomersBody => 'This month, by sales';

  @override
  String get salesDashNoSalesYet => 'No sales yet this month.';

  @override
  String salesDashOrderCount(Object count) {
    return '$count orders';
  }
}
