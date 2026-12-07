import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/utils/app_number_format.dart';
import 'package:secondary_sales/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// `৳1,250.00`
String money(double amount) => '৳${AppNumberFormat.currency.format(amount)}';

/// `12` or `2.5`
String qtyText(double qty) => AppNumberFormat.formatQuantity(qty);

/// The words and colour of an order's status.
(String, SmartTone) soStatusLabel(AppLocalizations l, SecondaryOrderStatus status) => switch (status) {
  SecondaryOrderStatus.savedOnPhone => (l.soStatusSaved, SmartTone.neutral),
  SecondaryOrderStatus.placed => (l.soStatusPlaced, SmartTone.warning),
  SecondaryOrderStatus.confirmed => (l.soStatusConfirmed, SmartTone.info),
  SecondaryOrderStatus.delivered => (l.soStatusDelivered, SmartTone.success),
  SecondaryOrderStatus.cancelled => (l.soStatusCancelled, SmartTone.danger),
};

IconData soStatusIcon(SecondaryOrderStatus status) => switch (status) {
  SecondaryOrderStatus.savedOnPhone => Icons.cloud_upload_outlined,
  SecondaryOrderStatus.placed => Icons.hourglass_top_rounded,
  SecondaryOrderStatus.confirmed => Icons.verified_rounded,
  SecondaryOrderStatus.delivered => Icons.local_shipping_rounded,
  SecondaryOrderStatus.cancelled => Icons.cancel_rounded,
};

/// "Cash" / "Credit".
String paymentLabel(AppLocalizations l, PaymentType payment) =>
    payment == PaymentType.cash ? l.soPaymentCash : l.soPaymentCredit;

/// The offer in a few words: "Buy 12 get 1" or "5% off from 12".
String offerText(AppLocalizations l, ProductOffer offer) => offer.isFreeGoods
    ? l.soOfferFreeGoods(qtyText(offer.forEach), qtyText(offer.freeQty))
    : offer.forEach > 1
    ? l.soOfferDiscountFrom(qtyText(offer.percent), qtyText(offer.forEach))
    : l.soOfferDiscount(qtyText(offer.percent));
