import 'package:flutter/widgets.dart';

abstract final class AppTestKeys {
  //======================================================================
  // Auth
  //======================================================================
  static const loginUsernameField = Key('login_username_field');
  static const loginPasswordField = Key('login_password_field');
  static const loginSubmitButton = Key('login_submit_button');
  static const registerDeviceScreen = Key('register_device_screen');
  static const changePasswordScreen = Key('change_password_screen');

  //======================================================================
  // Shared dialogs
  //======================================================================
  static const errorDialog = Key('error_dialog');
  static const errorDialogDismissButton = Key('error_dialog_dismiss_button');

  //======================================================================
  // Shared order catalogue (primary + secondary + MSL sheet)
  //======================================================================
  /// The tappable header of every catalogue category card.
  static const orderCategoryHeader = Key('order_category_header');
  static const orderQtyIncrement = Key('order_qty_increment');
  static const orderQtyDecrement = Key('order_qty_decrement');

  //======================================================================
  // Primary order
  //======================================================================
  static const primaryReviewOrderButton = Key('primary_review_order_button');
  static const primarySubmitOrderButton = Key('primary_submit_order_button');
  static const primaryOrderSubmittedScreen = Key('primary_order_submitted_screen');
  static const primaryBackToDashboardButton = Key('primary_back_to_dashboard_button');
  static const primaryNetPayable = Key('primary_net_payable');
  static const primarySubmittedOrderNumber = Key('primary_submitted_order_number');
  static const primarySubmittedGrandTotal = Key('primary_submitted_grand_total');

  //======================================================================
  // PO (purchase order) section — the same screens serve the distributor and
  // every approver (zonal, regional, sales manager)
  //======================================================================
  static const poListScreen = Key('po_list_screen');
  static const poSearchField = Key('po_search_field');

  static Key poListItem(String poNumber) => ValueKey('po_item_$poNumber');
  static const poDetailScreen = Key('po_detail_screen');

  /// The one role-specific action on the PO detail: Submit (distributor),
  /// Confirm (zonal), Approve (regional), Sales Approve (sales manager).
  static const poActionButton = Key('po_action_button');

  /// Opens the PO in the primary-order screen for editing, while the order allows it.
  static const poEditButton = Key('po_edit_button');

  /// Sends the PO back to draft, while the order allows it.
  static const poResetToDraftButton = Key('po_reset_to_draft_button');

  static Key poReceiptRow(int index) => ValueKey('po_receipt_row_$index');

  /// "PO" quick action on the higher-authority dashboard.
  static const higherAuthorityPoAction = Key('higher_authority_po_action');

  // GRN: receipt → challan → OTP → success
  static const grnChallanScreen = Key('grn_challan_screen');
  static const grnContinueButton = Key('grn_continue_button');
  static const grnOtpScreen = Key('grn_otp_screen');
  static const grnOtpField = Key('grn_otp_field');
  static const grnOtpConfirmButton = Key('grn_otp_confirm_button');
  static const grnSuccessScreen = Key('grn_success_screen');
  static const grnSuccessDashboardButton = Key('grn_success_dashboard_button');

  //======================================================================
  // Sales officer home
  //======================================================================
  /// Items of the floating bottom navigation, by position:
  /// 0 Home, 1 Routes, 2 Outlet, 3 Profile.
  static Key homeNavItem(int index) => ValueKey('home_nav_item_$index');

  // ---------------------------------------------------------------------------
  // Outlet create (sales officer): Outlet tab → 4-step form → OTP → success
  // ---------------------------------------------------------------------------
  /// The two ways into the form from the Outlet tab: the floating "+" when the
  /// pending list has entries, the button of the empty state when it has none.
  static const outletCreateFab = Key('outlet_create_fab');
  static const outletCreateEmptyButton = Key('outlet_create_empty_button');
  static const outletCreateScreen = Key('outlet_create_screen');

  /// Continue on steps 1–3, Submit For Approval on step 4.
  static const outletCreateContinueButton = Key('outlet_create_continue_button');

  // basic information
  static const outletNameField = Key('outlet_name_field');
  static const outletNameBanglaField = Key('outlet_name_bangla_field');
  static const outletOwnerNameField = Key('outlet_owner_name_field');
  static const outletMobileField = Key('outlet_mobile_field');
  static const outletCategoryDropdown = Key('outlet_category_dropdown');
  static const outletClassDropdown = Key('outlet_class_dropdown');
  static const outletTypeDropdown = Key('outlet_type_dropdown');
  static const outletMarketDropdown = Key('outlet_market_dropdown');

  //location
  static const outletAddressField = Key('outlet_address_field');
  static const outletCountryDropdown = Key('outlet_country_dropdown');
  static const outletDivisionDropdown = Key('outlet_division_dropdown');
  static const outletDistrictDropdown = Key('outlet_district_dropdown');
  static const outletUpazilaDropdown = Key('outlet_upazila_dropdown');
  static const outletThanaDropdown = Key('outlet_thana_dropdown');
  static const outletPostOfficeField = Key('outlet_post_office_field');
  static const outletPostalCodeField = Key('outlet_postal_code_field');

  // photos
  static const outletShopPhotoCard = Key('outlet_shop_photo_card');

  // Mobile verification (OTP) and the success page
  static const outletOtpScreen = Key('outlet_otp_screen');
  static const outletOtpField = Key('outlet_otp_field');
  static const outletOtpVerifyButton = Key('outlet_otp_verify_button');
  static const outletCreateSuccessScreen = Key('outlet_create_success_screen');
  static const outletSuccessDashboardButton = Key('outlet_success_dashboard_button');

  //======================================================================
  // Route plan → outlet details
  //======================================================================
  static const routePlanScreen = Key('route_plan_screen');
  static const routeOutletPrefix = 'route_outlet_';

  static Key routeOutlet(Object? id) => ValueKey('$routeOutletPrefix$id');
  static const routeMarketPrefix = 'route_market_';

  static Key routeMarket(Object? id) => ValueKey('$routeMarketPrefix$id');

  /// The outlet list under an expanded market card, present while it loads too.
  static const routeMarketOutlets = Key('route_plan_market_outlets');
  static const outletDetailsLoaded = Key('outlet_details_loaded');
  static const outletDetailsError = Key('outlet_details_error');
  static const takeOrderButton = Key('take_order_button');
  static const takeReturnButton = Key('take_return_button');

  //======================================================================
  // Secondary order
  //======================================================================
  static const secondaryReviewOrderButton = Key('secondary_review_order_button');
  static const secondarySubmitOrderButton = Key('secondary_submit_order_button');
  static const secondaryOrderConfirmedScreen = Key('secondary_order_confirmed_screen');
  static const secondaryBackToDashboardButton = Key('secondary_back_to_dashboard_button');
  static const secondaryNetPayable = Key('secondary_net_payable');
  static const secondaryConfirmedOrderNumber = Key('secondary_confirmed_order_number');
  static const secondaryConfirmedGrandTotal = Key('secondary_confirmed_grand_total');

  static Key batchOption(int index) => ValueKey('batch_option_$index');
  static const batchConfirmButton = Key('batch_confirm_button');

  //==================
  // MSL bottom sheet
  //==================
  static const mslSheet = Key('msl_sheet');
  static const mslSubmitButton = Key('msl_submit_button');
  static const mslNetPayable = Key('msl_net_payable');
  static const mslRowPrefix = 'msl_row_';

  static Key mslRow(int productId) => ValueKey('$mslRowPrefix$productId');
  static const mslRowDone = Key('msl_row_done');
  static const mslRowPending = Key('msl_row_pending');
  static const mslReasonDropdown = Key('msl_reason_dropdown');
  static const mslReasonDetailsField = Key('msl_reason_details_field');

  static Key mslReasonOption(int index) => ValueKey('msl_reason_option_$index');

  //======================================================================
  // Take return (sales officer): outlet details → return type → invoice or
  // non-invoice return → photo → review → confirmation
  //======================================================================
  static const returnTypeScreen = Key('return_type_screen');
  static const returnTypeInvoiceCard = Key('return_type_invoice_card');
  static const returnTypeNonInvoiceCard = Key('return_type_non_invoice_card');
  static const returnTypeContinueButton = Key('return_type_continue_button');
  static const invoiceReturnScreen = Key('invoice_return_screen');
  static const invoiceReturnItemsScreen = Key('invoice_return_items_screen');
  static const returnNoOrders = Key('return_no_orders');
  static const returnOrderPrefix = 'return_order_';

  static Key returnOrder(int orderId) => ValueKey('$returnOrderPrefix$orderId');

  static Key returnProduct(int index) => ValueKey('return_product_$index');
  static const nonInvoiceReturnScreen = Key('non_invoice_return_screen');
  static const returnTypeDropdown = Key('return_type_dropdown');
  static const returnReasonDropdown = Key('return_reason_dropdown');

  /// An entry of the menu `ReturnFieldDropdown` opens (non-invoice screen).
  static Key returnFieldOption(int index) => ValueKey('return_field_option_$index');
  static const returnPhotoButton = Key('return_photo_button');

  // The footer of both return screens.
  static const returnEstimatedAmount = Key('return_estimated_amount');
  static const returnReviewButton = Key('return_review_button');

  // Photo capture. `returnPhotoCameraReady` exists only while the live preview
  // is showing, so a test knows when the shutter will work.
  static const returnPhotoScreen = Key('return_photo_screen');
  static const returnPhotoCameraReady = Key('return_photo_camera_ready');
  static const returnPhotoShutter = Key('return_photo_shutter');
  static const returnPhotoNextButton = Key('return_photo_next_button');

  // Review & submit
  static const returnReviewScreen = Key('return_review_screen');

  /// Every product line on the review screen carries this key.
  static const returnReviewItem = Key('return_review_item');
  static const returnReviewTotalItems = Key('return_review_total_items');
  static const returnReviewTotal = Key('return_review_total');
  static const returnSubmitButton = Key('return_submit_button');

  // Return confirmation
  static const returnConfirmationScreen = Key('return_confirmation_screen');
  static const returnConfirmationReference = Key('return_confirmation_reference');
  static const returnConfirmationTotal = Key('return_confirmation_total');
  static const returnBackToOutletButton = Key('return_back_to_outlet_button');
  static const returnDashboardButton = Key('return_dashboard_button');

  //=======================================================================
  // Delivery settlement (distributor): list → New settlement → details →
  // Confirm settlement → Mark as done
  //====================================================================
  static const settlementListScreen = Key('settlement_list_screen');
  static const settlementNewButton = Key('settlement_new_button');

  /// A settlement in the list, by its id (`settlement_row_<settlementId>`).
  static Key settlementRow(int settlementId) => ValueKey('settlement_row_$settlementId');

  // New settlement form. The delivery person is the only required field.
  static const settlementCreateScreen = Key('settlement_create_screen');
  static const settlementPersonDropdown = Key('settlement_person_dropdown');

  /// An entry of the delivery person menu, by its position in the list.
  static Key settlementPersonOption(int index) => ValueKey('settlement_person_option_$index');
  static const settlementMarketsField = Key('settlement_markets_field');
  static const settlementOutletsField = Key('settlement_outlets_field');
  static const settlementCreateButton = Key('settlement_create_button');

  // Settlement details. One button moves the settlement forward: it reads
  // "Confirm settlement" on a draft and "Mark as done" on a confirmed one.
  static const settlementDetailsScreen = Key('settlement_details_screen');
  static const settlementDetailsError = Key('settlement_details_error');
  static const settlementActionButton = Key('settlement_action_button');

  // Cancel shows on a draft or confirmed settlement; Reset to draft on a confirmed one.
  static const settlementCancelButton = Key('settlement_cancel_button');
  static const settlementResetButton = Key('settlement_reset_button');

  //============================================================================
  // Claims (distributor): hub → trade offer claim (period → preview → submit),
  // damage claim (preview → line sheet → photo → submit)
  //=============================================================================
  static const claimsHubScreen = Key('claims_hub_screen');
  static const claimsTradeOfferTile = Key('claims_trade_offer_tile');
  static const claimsDamageTile = Key('claims_damage_tile');

  // The period picker of a trade offer claim.
  static const claimPeriodDialog = Key('claim_period_dialog');
  static const claimPeriodViewButton = Key('claim_period_view_button');
  static const claimPeriodCloseButton = Key('claim_period_close_button');

  // Claim details: a filed claim, or the preview of one about to be filed.
  static const claimDetailsScreen = Key('claim_details_screen');
  static const claimSubmitButton = Key('claim_submit_button');
  static const claimDiscardButton = Key('claim_discard_button');

  /// A claim line, by its position in the list.
  static Key claimLine(int index) => ValueKey('claim_line_$index');

  // The sheet a damage claim line opens: quantity, reason, photo.
  static const damageLineQuantityField = Key('damage_line_quantity_field');
  static const damageLineReasonDropdown = Key('damage_line_reason_dropdown');

  /// An entry of the damage reason menu, by its position in the list.
  static Key damageLineReasonOption(int index) => ValueKey('damage_line_reason_option_$index');
  static const damageLineCaptureButton = Key('damage_line_capture_button');
  static const damageLineAddButton = Key('damage_line_add_button');
  static const damageEvidenceScreen = Key('damage_evidence_screen');
  static const damageEvidenceCameraReady = Key('damage_evidence_camera_ready');
  static const damageEvidenceShutter = Key('damage_evidence_shutter');
  static const damageEvidenceContinueButton = Key('damage_evidence_continue_button');
}
