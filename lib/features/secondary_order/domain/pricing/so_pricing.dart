import 'package:equatable/equatable.dart';
import 'package:secondary_sales/features/secondary_order/domain/entities/secondary_order_entities.dart';

/// A cart line with its offer worked out.
class PricedLine extends Equatable {
  final SoLine line;

  /// Money off from the product's discount offer.
  final double discount;

  /// Free pieces from the product's free-goods offer.
  final double freeQty;

  const PricedLine({required this.line, this.discount = 0, this.freeQty = 0});

  double get net => line.gross - discount;

  bool get hasOffer => discount > 0 || freeQty > 0;

  @override
  List<Object?> get props => [line, discount, freeQty];
}

/// What the order comes to: each line, then the invoice.
class SoPricing extends Equatable {
  final List<PricedLine> lines;

  /// Sum of the lines before any offer.
  final double gross;

  /// Money off the lines (product offers).
  final double lineDiscount;

  /// Money off the whole invoice (invoice offer), on what is left after the line discounts.
  final double invoiceDiscount;

  /// The invoice offer that applied, if one did.
  final InvoiceOffer? invoiceOffer;

  /// The next invoice offer not reached yet, to say "৳1,200 more for 3% off".
  final InvoiceOffer? nextInvoiceOffer;

  const SoPricing({
    required this.lines,
    required this.gross,
    required this.lineDiscount,
    required this.invoiceDiscount,
    this.invoiceOffer,
    this.nextInvoiceOffer,
  });

  static const empty = SoPricing(lines: [], gross: 0, lineDiscount: 0, invoiceDiscount: 0);

  double get discount => lineDiscount + invoiceDiscount;

  /// What the outlet pays, rounded to the taka.
  double get net => (gross - discount).roundToDouble();

  double get rounding => net - (gross - discount);

  double get freePieces => lines.fold(0.0, (sum, l) => sum + l.freeQty);

  @override
  List<Object?> get props => [lines, gross, lineDiscount, invoiceDiscount, invoiceOffer, nextInvoiceOffer];
}

/// Works out an order's offers and totals. Pure — the cart page, the review page and the
/// repository all call it, so the numbers never drift apart.
abstract final class SoPricingCalculator {
  static SoPricing price(List<SoLine> lines, {List<InvoiceOffer> invoiceOffers = const []}) {
    final priced = [for (final line in lines) _priceLine(line)];
    final gross = priced.fold(0.0, (sum, l) => sum + l.line.gross);
    final lineDiscount = priced.fold(0.0, (sum, l) => sum + l.discount);
    final afterLines = gross - lineDiscount;

    // The best invoice offer reached, and the next one up.
    final offers = [...invoiceOffers]..sort((a, b) => a.minAmount.compareTo(b.minAmount));
    InvoiceOffer? applied;
    InvoiceOffer? next;
    for (final offer in offers) {
      if (afterLines >= offer.minAmount) {
        applied = offer;
      } else {
        next ??= offer;
      }
    }
    final invoiceDiscount = applied == null ? 0.0 : _round2(afterLines * applied.percent / 100);

    return SoPricing(
      lines: priced,
      gross: gross,
      lineDiscount: lineDiscount,
      invoiceDiscount: invoiceDiscount,
      invoiceOffer: applied,
      nextInvoiceOffer: lines.isEmpty ? null : next,
    );
  }

  static PricedLine _priceLine(SoLine line) {
    final offer = line.product.offer;
    if (offer == null || line.pieces < offer.forEach) return PricedLine(line: line);

    if (offer.isFreeGoods) {
      final sets = (line.pieces / offer.forEach).floorToDouble();
      return PricedLine(line: line, freeQty: sets * offer.freeQty);
    }
    return PricedLine(line: line, discount: _round2(line.gross * offer.percent / 100));
  }

  static double _round2(double value) => (value * 100).roundToDouble() / 100;
}
