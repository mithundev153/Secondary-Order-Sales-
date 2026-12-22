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
  String get quickLanguage => 'Language';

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
  String get tabDashboard => 'Dashboard';

  @override
  String get tabOrders => 'Orders';

  @override
  String get tabProfile => 'Profile';

  @override
  String get profileAccountTitle => 'Account';

  @override
  String get profileUserId => 'User ID';

  @override
  String get profileAppTitle => 'App';

  @override
  String get profileVersion => 'Version';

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
  String get salesStatusZonalApproval => 'Zonal Approval';

  @override
  String get salesDaStatus => 'DA status';

  @override
  String get salesDaSubmitted => 'DA submitted';

  @override
  String get salesDaApproved => 'DA approved';

  @override
  String get salesInvoiceStatus => 'Invoice status';

  @override
  String get salesNothingToInvoice => 'Nothing to invoice';

  @override
  String get salesToInvoice => 'To invoice';

  @override
  String get salesFullyInvoiced => 'Fully invoiced';

  @override
  String get salesPiReference => 'PI Ref. No.';

  @override
  String get salesApprovalDate => 'Approval date';

  @override
  String get salesStatusCancelled => 'Cancelled';

  @override
  String get salesSavedOnPhoneShort => 'Saved on phone';

  @override
  String get salesPickCustomer => 'Pick a customer';

  @override
  String get salesPickCustomerFirst => 'Pick the customer first';

  @override
  String get salesCustomerSearchHint => 'Search customer by name or code';

  @override
  String get salesNoCustomers => 'No customers found';

  @override
  String salesLimitMeta(Object amount) {
    return 'Credit limit $amount';
  }

  @override
  String get salesOverLimit => 'Balance is over the credit limit.';

  @override
  String get salesBalance => 'Balance';

  @override
  String get salesCreditLimit => 'Credit limit';

  @override
  String get salesCustomer => 'Customer';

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
  String salesProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count products', one: '1 product');
    return '$_temp0';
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
  String salesDashOrderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count orders', one: '1 order');
    return '$_temp0';
  }

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String notificationsUnread(Object count) {
    return '$count unread';
  }

  @override
  String notificationsBellLabel(Object count) {
    return 'Notifications, $count unread';
  }

  @override
  String get notificationsToday => 'Today';

  @override
  String get notificationsEarlier => 'Earlier';

  @override
  String get notificationsEmptyTitle => 'No notifications yet';

  @override
  String get notificationsEmptyBody => 'Updates on your sales orders show up here.';

  @override
  String get notificationsAll => 'All';

  @override
  String get notificationsUnreadTab => 'Unread';

  @override
  String get notificationsAllReadTitle => 'You\'re all caught up';

  @override
  String get notificationsAllReadBody => 'No unread notifications.';

  @override
  String get notificationsJustNow => 'Just now';

  @override
  String notificationsMinutesAgo(Object count) {
    return '$count min ago';
  }

  @override
  String get notifyApprovedTitle => 'Order approved';

  @override
  String notifyApprovedBody(Object number, Object customer) {
    return '$number for $customer is approved.';
  }

  @override
  String get notifyCancelledTitle => 'Order cancelled';

  @override
  String notifyCancelledBody(Object number, Object customer) {
    return '$number for $customer was cancelled.';
  }

  @override
  String get notifyZonalTitle => 'Waiting for zonal approval';

  @override
  String notifyZonalBody(Object number, Object customer) {
    return '$number for $customer passed sales approval and is with the zone now.';
  }

  @override
  String get notifyDeliveryTitle => 'Delivery approved';

  @override
  String notifyDeliveryBody(Object number, Object customer) {
    return '$number for $customer is cleared for delivery.';
  }

  @override
  String get notifyAcceptanceTitle => 'Needs acceptance';

  @override
  String notifyAcceptanceBody(Object number, Object count) {
    return '$number has $count cause(s) waiting for a manager\'s acceptance.';
  }

  @override
  String get salesOverLimitShort => 'Over limit';

  @override
  String get passwordForgotTitle => 'Forgot password';

  @override
  String get passwordForgotBody => 'Enter your login or email. Odoo will email you a link to set a new password.';

  @override
  String get passwordSendCode => 'Send code';

  @override
  String get passwordStepId => 'Your ID';

  @override
  String get passwordStepCode => 'Code';

  @override
  String get passwordStepDone => 'Done';

  @override
  String passwordCodeSentTo(Object destination) {
    return 'We sent a code to $destination. Enter it with your new password.';
  }

  @override
  String get passwordCodeSentGeneric =>
      'We sent a code to the phone or email on your account. Enter it with your new password.';

  @override
  String get passwordCodeLabel => 'Code';

  @override
  String passwordCodeRequired(Object length) {
    return 'Enter the $length-digit code.';
  }

  @override
  String get passwordResendCode => 'Resend code';

  @override
  String passwordResendIn(Object seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get passwordUseAnotherId => 'Use another ID';

  @override
  String get passwordNewLabel => 'New password';

  @override
  String get passwordNewRequired => 'Enter a new password';

  @override
  String get passwordConfirmLabel => 'Confirm new password';

  @override
  String get passwordMismatch => 'The passwords don\'t match';

  @override
  String passwordRules(Object min) {
    return 'At least $min characters, with a letter and a number';
  }

  @override
  String get passwordResetButton => 'Reset password';

  @override
  String get passwordResetDoneTitle => 'Password reset';

  @override
  String get passwordResetDoneBody => 'Sign in with your new password.';

  @override
  String get passwordBackToSignIn => 'Back to sign in';

  @override
  String get passwordChangeTitle => 'Change password';

  @override
  String get passwordChangeHint => 'Set a new password for your account';

  @override
  String get passwordChangeBody => 'Enter your current password, then the new one.';

  @override
  String get passwordCurrentLabel => 'Current password';

  @override
  String get passwordCurrentRequired => 'Enter your current password';

  @override
  String get passwordSameAsCurrent => 'The new password must be different';

  @override
  String get passwordChangeButton => 'Change password';

  @override
  String get passwordChanged => 'Password changed';

  @override
  String get passwordCurrentWrong => 'The current password is wrong';

  @override
  String get passwordResetLinkTitle => 'Check your email';

  @override
  String passwordResetLinkBody(Object destination) {
    return 'We emailed a link to $destination. Open it to set a new password, then sign in here.';
  }

  @override
  String get passwordResetLinkBodyGeneric => 'We emailed you a link. Open it to set a new password, then sign in here.';

  @override
  String get profileWorkTitle => 'Work';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileMobile => 'Mobile';

  @override
  String get profileCompany => 'Company';

  @override
  String get profileSalesTeam => 'Sales team';

  @override
  String get profileFunctionalUnits => 'Functional units';

  @override
  String get profileOperatingUnits => 'Operating units';

  @override
  String get profileJobTitle => 'Job title';

  @override
  String get profileEditTitle => 'Edit profile';

  @override
  String get profileEditHint => 'Email and phone numbers';

  @override
  String get profileEditBody => 'These are saved to your Odoo account. Your name and role are set by the admin.';

  @override
  String get profileSave => 'Save';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get profileEmailInvalid => 'Enter a valid email';

  @override
  String get profilePhoneInvalid => 'Enter a valid phone number';

  @override
  String get profileLoadFailed => 'Couldn\'t load your profile';

  @override
  String get profileTapToRetry => 'Tap to try again';

  @override
  String get roleSalesperson => 'Salesperson';

  @override
  String get roleTeamLead => 'Sales Team Lead';

  @override
  String get roleSalesManager => 'Sales Manager';

  @override
  String get roleZonalManager => 'Zonal Manager';

  @override
  String get roleDivisionalManager => 'Divisional Manager';

  @override
  String get profileMobileInvalid => 'A mobile is 11 digits starting with 01, e.g. 01712345678 (+880 in front is fine)';

  @override
  String get profilePhoneOrMobile => 'Phone / Mobile';

  @override
  String get profilePhoneHelper => 'Office or land phone with area code, e.g. 02-9123456';

  @override
  String get profilePhoneOnlyHelper => 'Your mobile (01712345678) or a land phone with area code (02-9123456)';

  @override
  String get profileMobileHelper => 'Bangladesh mobile: 01 + 9 digits. Saved as +8801712345678';

  @override
  String get profileNotSaved => 'Odoo didn\'t keep the change. Ask the admin to check your contact in Odoo.';

  @override
  String get salesOfflineFormTitle => 'You\'re offline — you can still order';

  @override
  String get salesOfflineFormBody =>
      'This order is saved on this phone and goes to Odoo by itself when you\'re back online. Until then it shows in Orders as \"Saved on phone\".';

  @override
  String get syncHowTitle => 'How offline orders work';

  @override
  String get syncHowOfflineTitle => 'No internet? Keep selling';

  @override
  String get syncHowOfflineBody =>
      'New orders are saved on this phone. In Orders they show at the top as \"Saved on phone\".';

  @override
  String get syncHowOnlineTitle => 'Back online, they go by themselves';

  @override
  String get syncHowOnlineBody =>
      'Orders are sent when the internet comes back, when you open the app, and every 15 minutes. Tap Sync now to send them at once.';

  @override
  String get syncHowFailedTitle => 'Couldn\'t sync? Tap the order';

  @override
  String get syncHowFailedBody =>
      'You\'ll see Odoo\'s reason. Fix it (or ask your manager), then tap Try again — or Discard it.';

  @override
  String syncOrderFor(String customer) {
    return 'New order · $customer';
  }

  @override
  String get offlineDataTitle => 'Offline data';

  @override
  String get offlineDataBody =>
      'What the app keeps on this phone to work without internet. It updates by itself when you\'re online.';

  @override
  String get offlineDataNever => 'Not downloaded yet';

  @override
  String offlineDataLast(String date, String time) {
    return 'Downloaded $date, $time';
  }

  @override
  String get offlineDataDownload => 'Download now';

  @override
  String get offlineDataDownloading => 'Downloading…';

  @override
  String get offlineDataPreparing => 'Getting ready for offline';

  @override
  String offlineDataProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String get offlineDataReady => 'Ready to work offline';

  @override
  String get offlineDataFailed => 'Some data couldn\'t download. It will try again when you\'re online.';

  @override
  String get offlineStepChoices => 'Order form choices';

  @override
  String get offlineStepCustomers => 'Customers';

  @override
  String get offlineStepProducts => 'Products';

  @override
  String get offlineStepOrders => 'Your orders';

  @override
  String get offlineStepDashboard => 'Dashboard';

  @override
  String get offlineStepNotifications => 'Notifications';

  @override
  String get offlineStepProfile => 'Profile';

  @override
  String offlineStepCount(int count) {
    return '$count saved';
  }

  @override
  String get notifyDraftTitle => 'Order saved in Odoo';

  @override
  String notifyDraftBody(Object number, Object customer) {
    return '$number for $customer is a draft. Open it to submit for approval.';
  }

  @override
  String get notifySubmittedTitle => 'Sent for approval';

  @override
  String notifySubmittedBody(Object number, Object customer) {
    return '$number for $customer is waiting for sales approval.';
  }

  @override
  String get salesDownloadPdf => 'Download PDF';

  @override
  String get salesPdfSaved => 'PDF saved on this phone';

  @override
  String salesPdfSavedAt(String path) {
    return 'PDF saved. No app on this phone opens PDFs — it\'s at $path';
  }

  @override
  String get offlineDataUnreachable =>
      'Couldn\'t reach the Odoo server (internet off, or not on the office network). The app uses what\'s saved on this phone and tries again by itself.';

  @override
  String get salesAfterOrder => 'After this order';

  @override
  String get salesCheckingCredit => 'Checking credit with Odoo…';

  @override
  String salesWillCrossLimit(String amount) {
    return 'This order goes $amount over the credit limit — it will need approval.';
  }

  @override
  String get salesChannelsForCustomer => 'Only the channels of this customer\'s functional units';

  @override
  String get salesAttachments => 'Documents';

  @override
  String get salesAttachmentsHint =>
      'Add the customer\'s PO or other papers (photo or PDF). Retail orders need at least one.';

  @override
  String get salesTakePhoto => 'Take photo';

  @override
  String get salesChooseFile => 'Choose file';

  @override
  String get salesOrderAgain => 'Order again';

  @override
  String get salesDeliveryStatus => 'Delivery';

  @override
  String get salesDeliveries => 'Delivery orders';

  @override
  String get salesAmountInvoiced => 'Billed';

  @override
  String get salesAmountToInvoice => 'Still to bill';

  @override
  String get salesPaymentStatus => 'Payment';

  @override
  String get salesPaymentPaid => 'Paid in full';

  @override
  String get salesPaymentPartial => 'Partly paid';

  @override
  String get salesPaymentNotPaid => 'Not paid';

  @override
  String get salesAmountPaid => 'Paid';

  @override
  String get salesAmountDue => 'Payment due';

  @override
  String get reportShare => 'Share';

  @override
  String get salesDraftResumeTitle => 'Continue your order?';

  @override
  String salesDraftResumeMessage(String customer, int count, String when) {
    return 'You were making an order for $customer ($count products), $when. Pick up where you left off?';
  }

  @override
  String get salesDraftContinue => 'Continue';

  @override
  String get salesDraftDiscard => 'Start new';

  @override
  String get customerRequestsTitle => 'Customer requests';

  @override
  String get customerRequestsDrawerHint => 'Ask for a new customer, see approvals';

  @override
  String get customerRequestsHint =>
      'New customers you asked for. An admin checks each one in Odoo; once approved you can order for them.';

  @override
  String get customerRequestsEmpty => 'No requests yet';

  @override
  String get customerRequestsEmptyHint => 'Customer not in the list? Send their details and an admin will add them.';

  @override
  String get customerRequestNew => 'New customer';

  @override
  String get customerRequestFromOrder => 'Customer not in the list? Request a new one';

  @override
  String get customerRequestTitle => 'New customer';

  @override
  String get customerRequestHowItWorks =>
      'Fill in the shop\'s details and send. An admin checks them in Odoo and approves; then the customer appears in your list. Works offline too.';

  @override
  String get customerRequestAbout => 'Customer';

  @override
  String get customerRequestName => 'Shop / company name';

  @override
  String get customerRequestNameHint => 'e.g. Rahim Traders';

  @override
  String get customerRequestNameRequired => 'Enter the shop or company name (at least 3 letters)';

  @override
  String get customerRequestContact => 'Contact person';

  @override
  String get customerRequestType => 'Customer type';

  @override
  String get customerRequestUnits => 'Functional units (what they buy)';

  @override
  String get customerRequestContactCard => 'Contact and address';

  @override
  String get customerRequestMobileRequired => 'Enter a mobile number';

  @override
  String get customerRequestStreet => 'Address';

  @override
  String get customerRequestStreetHint => 'Shop no., road, market';

  @override
  String get customerRequestStreetRequired => 'Enter the address';

  @override
  String get customerRequestCity => 'Area / city';

  @override
  String get customerRequestCityHint => 'e.g. Mirpur, Dhaka';

  @override
  String get customerRequestCityRequired => 'Enter the area or city';

  @override
  String get customerRequestPhoto => 'Shop photo';

  @override
  String get customerRequestPhotoHint => 'A photo of the shop front helps the admin check it. Optional.';

  @override
  String get customerRequestGallery => 'Gallery';

  @override
  String get customerRequestDocuments => 'Documents';

  @override
  String get customerRequestDocumentsHint => 'Trade licence, NID, TIN or BIN, if you have them. Optional.';

  @override
  String get customerRequestNote => 'Note for the admin';

  @override
  String get customerRequestNoteHint => 'Anything the admin should know (credit asked, route…)';

  @override
  String get customerRequestSend => 'Send for approval';

  @override
  String get customerRequestFix => 'Fix the fields marked in red';

  @override
  String get customerRequestPickUnit => 'Pick at least one functional unit';

  @override
  String get customerRequestPickType => 'Pick the customer type';

  @override
  String get customerRequestChecking => 'Checking for the same customer…';

  @override
  String get customerRequestSimilarTitle => 'Customer may already exist';

  @override
  String customerRequestSimilarMessage(String list) {
    return 'Odoo already has a customer with this name or mobile:\n\n$list\n\nSend a new request anyway?';
  }

  @override
  String get customerRequestWaiting => 'waiting for approval';

  @override
  String get customerRequestSendAnyway => 'Send anyway';

  @override
  String get customerRequestSent => 'Sent. An admin will check and approve it.';

  @override
  String get customerRequestOnPhone => 'Saved on the phone. It goes to Odoo as soon as you\'re online.';

  @override
  String get customerRequestStatusOnPhone => 'On phone';

  @override
  String get customerRequestStatusPending => 'Waiting';

  @override
  String get customerRequestStatusApproved => 'Approved';

  @override
  String get customerRequestStatusRejected => 'Rejected';

  @override
  String syncCustomerFor(String name) {
    return 'New customer · $name';
  }

  @override
  String get customersTitle => 'My customers';

  @override
  String get customersDrawerHint => 'Your customers, who hasn\'t ordered lately';

  @override
  String get customersSearchHint => 'Search by name, code or phone';

  @override
  String get customersAll => 'All';

  @override
  String get customersQuiet30 => 'No order 30+ days';

  @override
  String get customersQuiet60 => 'No order 60+ days';

  @override
  String get customersNever => 'Never ordered';

  @override
  String get customersNeverOrdered => 'Never ordered';

  @override
  String get customersOrderedToday => 'Ordered today';

  @override
  String customersLastOrder(int days) {
    return 'Last order $days days ago';
  }

  @override
  String customersOrderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count orders', one: '1 order');
    return '$_temp0';
  }

  @override
  String get customersEmpty => 'No customers yet';

  @override
  String get customersAllActive => 'Everyone has ordered lately';

  @override
  String get customerCall => 'Call';

  @override
  String get customerCallFailed => 'Couldn\'t open the phone app';

  @override
  String get customerMoney => 'Balance and credit';

  @override
  String get customerAddresses => 'Addresses';

  @override
  String get customerRecentOrders => 'Latest orders';

  @override
  String get approvalsTitle => 'Approvals';

  @override
  String get approvalsDrawerHint => 'Orders waiting for your approval';

  @override
  String approvalsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders are waiting for you. Oldest first.',
      one: '1 order is waiting for you. Oldest first.',
    );
    return '$_temp0';
  }

  @override
  String get approvalsEmpty => 'Nothing to approve';

  @override
  String get approvalsEmptyHint => 'Orders you approve in Odoo (as approver, zonal or divisional manager) show here.';

  @override
  String get approvalApprove => 'Approve';

  @override
  String get approvalReject => 'Reject';

  @override
  String get approvalApproveTitle => 'Approve this order?';

  @override
  String approvalApproveMessage(String number) {
    return '$number moves on to its next step.';
  }

  @override
  String approvalApproveWithCauses(String number, int count) {
    return '$number needs acceptance for $count reason(s), shown on the order. Approve anyway?';
  }

  @override
  String get approvalApproved => 'Order approved';

  @override
  String get approvalRejectTitle => 'Reject this order?';

  @override
  String approvalRejectMessage(String number) {
    return '$number goes back to the salesperson. Say why, so they can fix it.';
  }

  @override
  String get approvalRejectReason => 'Reason';

  @override
  String get approvalRejected => 'Order rejected';

  @override
  String salesInStock(String amount) {
    return 'In stock: $amount';
  }

  @override
  String salesOnlyInStock(String amount) {
    return 'Only $amount in stock';
  }

  @override
  String get salesOutOfStock => 'Out of stock';

  @override
  String salesInStockNote(String amount) {
    return '$amount can be sold from stock now.';
  }

  @override
  String salesShortOfStockNote(String amount) {
    return 'Only $amount in stock. The rest will be delivered when stock arrives; tell the customer.';
  }

  @override
  String get salesOutOfStockNote => 'Out of stock now. You can still order; it is delivered when stock arrives.';

  @override
  String get duesSee => 'See dues';

  @override
  String get duesTitle => 'Customer dues';

  @override
  String get duesTotal => 'Total due';

  @override
  String get duesOverdue => 'Overdue';

  @override
  String duesLastPayment(String amount, String date) {
    return 'Last payment: $amount on $date';
  }

  @override
  String get duesNoPayment => 'No payment found';

  @override
  String get duesNone => 'Nothing due';

  @override
  String get duesNoneHint => 'This customer has no unpaid invoices.';

  @override
  String get duesAging => 'By how late';

  @override
  String get duesNotYet => 'Not due yet';

  @override
  String get duesDays30 => '1–30 days late';

  @override
  String get duesDays60 => '31–60 days late';

  @override
  String get duesDays90 => '61–90 days late';

  @override
  String get duesDaysOver90 => 'Over 90 days late';

  @override
  String duesInvoices(int count) {
    return 'Unpaid invoices ($count)';
  }

  @override
  String duesDueOn(String date) {
    return 'due $date';
  }

  @override
  String duesDaysLate(int days) {
    return '$days days late';
  }

  @override
  String duesOf(String amount) {
    return 'of $amount';
  }

  @override
  String salesOffersTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offers for this customer',
      one: '1 offer for this customer',
    );
    return '$_temp0';
  }

  @override
  String get salesOfferFree => 'Free product';

  @override
  String get salesOfferDiscount => 'Discount';

  @override
  String get salesOfferForCustomer => 'For this customer';

  @override
  String salesOfferUntil(String date) {
    return 'until $date';
  }

  @override
  String get salesOfferApplied => 'Applied';

  @override
  String get salesOffersHint =>
      'Add the offer\'s products: Odoo applies the offer and adds its free products when the order is saved.';

  @override
  String salesMaxDiscount(String amount) {
    return 'Max discount allowed: $amount';
  }

  @override
  String get salesAutoFromOdoo => 'Filled in from Odoo. Change any field if needed.';

  @override
  String get salesPriceFirstTitle => 'Unit price first';

  @override
  String get salesPriceFirstMessage =>
      'Enter the unit price before the commission. The commission is worked out from the price.';

  @override
  String get salesOdooSays => 'Odoo';

  @override
  String get salesOfferTag => 'Offer';

  @override
  String salesOfferFreeRule(String each, String gift, String product) {
    return 'For each $each, $gift free: $product';
  }

  @override
  String salesOfferDiscountRule(String off, String min) {
    return '$off off from $min';
  }

  @override
  String salesOfferEarned(String qty) {
    return '+$qty free';
  }

  @override
  String salesOfferYouGet(String qty) {
    return 'this quantity gets $qty free (added by Odoo on saving)';
  }

  @override
  String salesOfferNeedMore(String qty) {
    return 'add $qty more for the offer';
  }

  @override
  String get salesFreeLine => 'Free';

  @override
  String get salesDocumentsRequired =>
      'This sales process needs a document (PO, photo…) before the order is sent. Add one under Documents.';

  @override
  String get salesProgramsApplied => 'Trade offers applied';

  @override
  String get salesLog => 'Log';

  @override
  String get salesLogHint => 'Messages, notes and changes on this order, as on the web.';

  @override
  String get salesLogOpen => 'Open log';

  @override
  String get salesLogEmpty => 'Nothing in the log yet';

  @override
  String get salesLogNote => 'Note';

  @override
  String get salesNoPi =>
      'This customer has no confirmed proforma invoice (PI). An L/C, TT or contract order needs one: ask for it on the web.';

  @override
  String get salesPriceNotApproved => 'Odoo: this unit price is not the approved one; the order will need acceptance.';

  @override
  String get salesCommissionOutOfRange => 'Odoo: the commission is outside its allowed range (+/-).';

  @override
  String get salesPriceNotApprovedShort => 'Price not approved';

  @override
  String get salesCommissionOutOfRangeShort => 'Commission out of range';

  @override
  String get salesOfferDiscountLine => 'Offer discount';

  @override
  String salesDaQty(String qty) {
    return 'DA $qty';
  }

  @override
  String salesBlockedQty(String qty) {
    return 'Blocked $qty';
  }

  @override
  String salesPendingSchedule(String qty) {
    return 'To schedule $qty';
  }

  @override
  String get salesLcReference => 'LC';

  @override
  String get salesDiscountButton => 'Discount';

  @override
  String get salesDiscountLines => '% on every line';

  @override
  String get salesDiscountOrder => '% on the order';

  @override
  String get salesDiscountAmount => 'Fixed amount';

  @override
  String get salesApply => 'Apply';

  @override
  String get salesDiscountApplied => 'Discount applied';

  @override
  String get salesDocumentsNone => 'No files on this order yet.';

  @override
  String get salesDocumentsHint => 'Tap a file to open it. Pictures open full screen.';

  @override
  String get approvalsNotApprover => 'You approve at no level';

  @override
  String get approvalsNotApproverHint =>
      'In Odoo, your user is not in the approval group of any sales channel level (e.g. Sales Zonal Manager, Head of Sale, Head of Account). Ask the admin to add you to the right group.';

  @override
  String get approvalsYourLevels => 'You approve at:';

  @override
  String get tabCustomers => 'Customers';

  @override
  String get profileEditShort => 'Edit';

  @override
  String customersTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count customers', one: '1 customer');
    return '$_temp0';
  }

  @override
  String get quickDrafts => 'Drafts';

  @override
  String get quickNewCustomer => 'New customer';

  @override
  String get filterToday => 'Today';

  @override
  String get filterLast7Days => 'Last 7 days';

  @override
  String get filterThisMonth => 'This month';

  @override
  String get filterLastMonth => 'Last month';

  @override
  String get filterCustomRange => 'Custom range';

  @override
  String get filtersNoneChosen => 'Nothing chosen: showing everything';

  @override
  String filtersChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filters chosen',
      one: '1 filter chosen',
    );
    return '$_temp0';
  }

  @override
  String get filtersReset => 'Reset';

  @override
  String salesSearchResults(int count, String query) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results for \"$query\"',
      one: '1 result for \"$query\"',
    );
    return '$_temp0';
  }

  @override
  String salesDashLastMonth(String amount) {
    return 'Last month $amount';
  }

  @override
  String salesDashDayOfMonth(int day, int days) {
    return 'Day $day of $days';
  }

  @override
  String get salesDashLast7Days => 'Last 7 days';

  @override
  String salesDashShare(int percent) {
    return '$percent% of month';
  }

  @override
  String get salesDashRecentOrders => 'Recent orders';

  @override
  String get salesDashMore => 'More';

  @override
  String get salesDashNoLastMonth => 'Nothing last month';

  @override
  String get salesDashFromLastMonth => 'vs last month';

  @override
  String get salesDashThisMonth => 'this month';

  @override
  String get salesDashOrderedThisMonth => 'ordered this month';

  @override
  String get salesDashPerOrder => 'per order';

  @override
  String get salesDashTrendShort => 'Approved and waiting orders';

  @override
  String get salesDashSalesTitle => 'Sales';

  @override
  String get salesDashWeekShort => 'Week';

  @override
  String get salesDashSixMonthsShort => '6 mo';

  @override
  String salesDashTotalInDays(String amount) {
    return '$amount in 7 days';
  }

  @override
  String salesDashTotalInMonths(String amount) {
    return '$amount in 6 months';
  }

  @override
  String get salesDashBestDay => 'Best day';

  @override
  String get salesDashNewThisMonth => 'New this month';

  @override
  String salesDashMoreCount(int count) {
    return 'See all $count';
  }

  @override
  String get drawerLanguage => 'Language';

  @override
  String get drawerAllSynced => 'All synced';

  @override
  String get passwordSendLink => 'Send reset link';

  @override
  String get passwordResendEmail => 'Send again';

  @override
  String get passwordResetNoUser => 'No account with this login or email. Check it and try again.';

  @override
  String get passwordResetNoEmail =>
      'Your account has no email address, so a reset link can\'t be sent. Ask your admin to reset your password.';

  @override
  String get passwordResetMailFailed =>
      'The server couldn\'t send the email right now. Try again later, or ask your admin.';

  @override
  String get passwordResetUnavailable =>
      'Password reset is switched off on the server. Ask your admin to reset your password.';

  @override
  String get passwordResetTipSpam => 'Not in your inbox? Look in Spam or Promotions.';

  @override
  String get passwordResetTipNetwork =>
      'The link opens the company\'s Odoo page: open it where Odoo can be reached (e.g. on the office network).';

  @override
  String get passwordResetTipExpiry => 'The link works once and for a limited time. If it has expired, send it again.';

  @override
  String get passwordCurrentHint => 'The password you sign in with now';

  @override
  String get passwordNewHint => 'e.g. Rahim@2026 (8+ letters and numbers)';

  @override
  String get passwordConfirmHint => 'Type the new password again';

  @override
  String get dashApprovalsTitle => 'Waiting for your approval';

  @override
  String get dashApprovalsLoading => 'Checking…';

  @override
  String get dashApprovalsClear => 'All clear: nothing is waiting for you';

  @override
  String dashApprovalsOldest(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'The oldest has waited $days days',
      one: 'The oldest has waited 1 day',
      zero: 'The oldest came in today',
    );
    return '$_temp0';
  }

  @override
  String dashApprovalsSeeAll(int count) {
    return 'See all $count';
  }

  @override
  String get dashApprovalsToday => 'today';

  @override
  String dashApprovalsDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(days, locale: localeName, other: '$days days ago', one: '1 day ago');
    return '$_temp0';
  }

  @override
  String teamSalesInMonth(String month) {
    return 'Team sales in $month';
  }

  @override
  String get teamOrdersTitle => 'Team orders';

  @override
  String get teamCustomersTitle => 'Team customers';

  @override
  String get teamTitle => 'My team';

  @override
  String teamMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count salespeople', one: '1 salesperson');
    return '$_temp0';
  }

  @override
  String teamActiveThisMonth(int count) {
    return '$count sold this month';
  }

  @override
  String teamWaiting(int count) {
    return '$count waiting';
  }

  @override
  String get teamNoSalesThisMonth => 'No sales this month yet';

  @override
  String teamAllOrders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders in all',
      one: '1 order in all',
    );
    return '$_temp0';
  }

  @override
  String get teamEmpty => 'No salespeople in your area yet.';

  @override
  String get topSalespeopleTitle => 'Top salespeople';
}
