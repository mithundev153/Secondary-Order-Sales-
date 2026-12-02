/// A batch/lot the user can choose between in `QtyInputDialog`.
///
/// Deliberately owned by `core` rather than by a feature. The dialog is shared
/// UI reached from several sales-officer journeys, so it must not depend on any
/// role's data models — features map their own models onto this type at the
/// call site instead.
class QtyLotOption {
  const QtyLotOption({
    required this.lotId,
    required this.batchNumber,
    required this.quantity,
    required this.mrp,
    this.tp = 0.0,
    this.expiryLabel,
    this.isFefoDefault = false,
  });

  final int lotId;
  final String batchNumber;
  final double quantity;

  /// Retail price, shown alongside [tp] for reference only.
  final double mrp;

  /// Trade price — the price the order is calculated on, and the one the
  /// dialog leads with. 0 when the batch has no trade price.
  final double tp;

  /// Display-ready expiry text, or null when the batch has no usable expiry.
  /// Normalising happens in the mapper so the dialog never sees raw JSON values.
  final String? expiryLabel;

  final bool isFefoDefault;
}
