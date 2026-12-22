import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';

/// An order's totals: the lines' subtotals (taxable, VAT excluded), VAT when the order is under
/// VAT, what is due, and the agents' commission.
class SalesOrderTotals {
  final double gross;
  final double discount;
  final double taxable;
  final double vatAmount;
  final double total;
  final double commission;

  const SalesOrderTotals({
    required this.gross,
    required this.discount,
    required this.taxable,
    required this.vatAmount,
    required this.total,
    required this.commission,
  });

  static const empty = SalesOrderTotals(gross: 0, discount: 0, taxable: 0, vatAmount: 0, total: 0, commission: 0);
}

/// The order's arithmetic in one place, used by the form, the review page and the repository, so
/// the numbers never drift apart.
abstract final class SalesOrderMath {
  /// Bangladesh's standard VAT rate.
  static const double vatRate = 15;

  static SalesOrderTotals totals(List<OrderLineDraft> lines, {VatType? vat}) {
    final gross = lines.fold(0.0, (sum, line) => sum + line.gross);
    final taxable = lines.fold(0.0, (sum, line) => sum + line.subtotal);
    final vatAmount = vat == VatType.vat ? _round2(taxable * vatRate / 100) : 0.0;
    return SalesOrderTotals(
      gross: gross,
      discount: gross - taxable,
      taxable: taxable,
      vatAmount: vatAmount,
      total: taxable + vatAmount,
      commission: lines.fold(0.0, (sum, line) => sum + line.commission),
    );
  }

  /// Why this order needs acceptance, as the web shows it: a product with no price on the
  /// pricelist, a price under the pricelist's, and — on credit — going over the credit limit.
  ///
  /// [priceOf] is the price Odoo works out for a product, when it was asked; it wins over the
  /// pricelist's fixed price.
  static List<AcceptanceCause> causes(
    OrderHeader header,
    List<OrderLineDraft> lines, {
    required double total,
    double? Function(int productId)? priceOf,
  }) {
    final pricelist = header.pricelist;
    return [
      for (final line in lines)
        if (line.qty > 0)
          switch (priceOf?.call(line.product.id) ?? pricelist?.priceOf(line.product.id)) {
            null => NoExistingPrice(product: line.product.name, requested: line.unitPrice),
            final double list when line.unitPrice < list => BelowListPrice(
              product: line.product.name,
              requested: line.unitPrice,
              listPrice: list,
            ),
            _ => null,
          },
      if ((header.type?.isCredit ?? false) &&
          header.customer.creditLimit > 0 &&
          header.customer.balance + total > header.customer.creditLimit)
        CreditLimitExceeded(balanceAfter: header.customer.balance + total, creditLimit: header.customer.creditLimit),
    ].nonNulls.toList();
  }

  static double _round2(double v) => (v * 100).roundToDouble() / 100;
}
