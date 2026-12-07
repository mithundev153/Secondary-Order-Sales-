import 'package:flutter/material.dart';
import 'package:secondary_sales/core/common/domain/entities/status_object.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tone.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';

/// Grey, for a status that is not moving yet (a draft) or one the app does not know.
const DashboardTone _neutral = DashboardTone(AppColors.steel400, ink: AppColors.fgSoft, soft: AppColors.bgMuted);

/// The one place an order's status picks its colour, so the order history list, the outlet's
/// history card and its detail sheet all agree:
///
/// - draft / sent — grey: nothing has happened yet;
/// - pending, pending sync, submitted — amber: waiting on someone;
/// - confirmed (Odoo `sale`), approved — blue: accepted, on its way;
/// - invoiced — teal;
/// - delivered, done, synced, completed — green;
/// - partially delivered — amber;
/// - cancelled, rejected — red.
DashboardTone orderStatusTone(String status) => switch (status.trim().toLowerCase()) {
  'draft' || 'sent' => _neutral,
  'pending' || 'pending_sync' || 'submitted' || 'waiting' => DashboardTone.warning,
  'confirmed' || 'confirm' || 'sale' || 'approved' => DashboardTone.info,
  'invoiced' => DashboardTone.teal,
  'delivered' || 'done' || 'synced' || 'completed' || 'full' => DashboardTone.success,
  'partial' || 'partially_delivered' => DashboardTone.warning,
  'cancelled' || 'cancel' || 'canceled' || 'rejected' => DashboardTone.danger,
  _ => _neutral,
};

/// A return status, as one word — "Fully Received", "fully-received" and `fully_received` all
/// read the same.
String _normalized(String raw) => raw.trim().toLowerCase().replaceAll(RegExp(r'[^a-z]+'), '_');

enum _ReturnBucket { draft, waiting, approved, partial, received, cancelled, unknown }

/// Which kind of return status [raw] is, by the words in it rather than one exact spelling, so
/// whatever the API sends for "fully received" still reads as received.
_ReturnBucket _returnBucket(String raw) {
  final v = _normalized(raw);
  if (v.isEmpty) return _ReturnBucket.unknown;
  if (v.contains('cancel') || v.contains('reject')) return _ReturnBucket.cancelled;
  if (v.contains('partial')) return _ReturnBucket.partial;
  if (v.contains('receiv') || v.contains('done') || v.contains('credit') || v.contains('complet')) {
    return _ReturnBucket.received;
  }
  if (v.contains('approv')) return _ReturnBucket.approved;
  if (v.contains('confirm') || v.contains('submit') || v.contains('pending') || v.contains('wait')) {
    return _ReturnBucket.waiting;
  }
  if (v.contains('draft')) return _ReturnBucket.draft;
  return _ReturnBucket.unknown;
}

/// Reads the [StatusObject]'s value, and its label when the value says nothing the app knows.
_ReturnBucket _returnBucketOf(StatusObject status) {
  final byValue = _returnBucket(status.value);
  return byValue != _ReturnBucket.unknown ? byValue : _returnBucket(status.label);
}

DashboardTone _returnTone(_ReturnBucket bucket) => switch (bucket) {
  _ReturnBucket.draft || _ReturnBucket.unknown => _neutral,
  _ReturnBucket.waiting => DashboardTone.info,
  _ReturnBucket.approved => DashboardTone.brand,
  _ReturnBucket.partial => DashboardTone.warning,
  _ReturnBucket.received => DashboardTone.success,
  _ReturnBucket.cancelled => DashboardTone.danger,
};

IconData _returnIcon(_ReturnBucket bucket) => switch (bucket) {
  _ReturnBucket.draft => Icons.edit_note_rounded,
  _ReturnBucket.waiting => Icons.schedule_rounded,
  _ReturnBucket.approved => Icons.verified_outlined,
  _ReturnBucket.partial => Icons.inventory_2_outlined,
  _ReturnBucket.received => Icons.check_circle_outline,
  _ReturnBucket.cancelled => Icons.cancel_outlined,
  _ReturnBucket.unknown => Icons.info_outline,
};

/// A return's status colour, as the return detail page colours it:
///
/// - draft — grey;
/// - confirmed / submitted — blue: waiting for approval;
/// - approved — brand blue;
/// - partially received — amber;
/// - fully received, done, credited — green;
/// - cancelled, rejected — red.
DashboardTone returnStatusTone(String status) => _returnTone(_returnBucket(status));

/// [returnStatusTone] for a whole status, falling back to its label.
DashboardTone returnStatusToneOf(StatusObject status) => _returnTone(_returnBucketOf(status));

/// The icon beside a return's status.
IconData returnStatusIcon(String status) => _returnIcon(_returnBucket(status));

/// [returnStatusIcon] for a whole status, falling back to its label.
IconData returnStatusIconOf(StatusObject status) => _returnIcon(_returnBucketOf(status));

/// An order status's colour, for widgets that take a single colour.
Color orderStatusColor(String status) => orderStatusTone(status).strong;

/// The badge an order shows for its status.
///
/// A delivered order reports how much of it was delivered instead of a bare
/// "Delivered" — "Fully Delivered" in green, "Partially Delivered" in orange.
/// Delivery progress is not shown for any other status, nor for a delivered
/// order whose [deliveryStatus] is missing or is neither `full` nor `partial`;
/// those keep their own status label and colour.
({String label, Color color}) orderStatusBadge({required StatusObject status, StatusObject? deliveryStatus}) {
  if (status.value == 'delivered' && deliveryStatus != null && deliveryStatus.label.isNotEmpty) {
    switch (deliveryStatus.value) {
      case 'full':
        return (label: deliveryStatus.label, color: AppColors.success);
      case 'partial':
        return (label: deliveryStatus.label, color: AppColors.warning);
    }
  }

  return (label: status.label, color: orderStatusColor(status.value));
}
