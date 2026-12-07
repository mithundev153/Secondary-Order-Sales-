import 'package:equatable/equatable.dart';

/// A shop the order is for.
class Outlet extends Equatable {
  final int id;
  final String name;
  final String code;
  final String owner;
  final String phone;
  final String address;

  /// The market / route it is on, e.g. "Mirpur-10".
  final String market;

  /// Money the outlet already owes (credit sales not yet collected).
  final double due;

  const Outlet({
    required this.id,
    required this.name,
    required this.code,
    this.owner = '',
    this.phone = '',
    this.address = '',
    this.market = '',
    this.due = 0,
  });

  @override
  List<Object?> get props => [id, name, code, owner, phone, address, market, due];
}

class SoCategory extends Equatable {
  final int id;
  final String name;
  final int productCount;

  const SoCategory({required this.id, required this.name, required this.productCount});

  @override
  List<Object?> get props => [id, name, productCount];
}

/// A way a product is sold — a piece, a box of 12. [factor] counts base units (pieces).
class SoPack extends Equatable {
  final int id;
  final String name;
  final double factor;

  const SoPack({required this.id, required this.name, required this.factor});

  bool get isBase => factor == 1;

  @override
  List<Object?> get props => [id, name, factor];
}

/// A trade offer on one product, counted in base units (pieces):
///
/// - free goods — every [forEach] pieces bought, [freeQty] pieces free ("Buy 12 get 1");
/// - discount — [percent] % off the line, once at least [forEach] pieces are bought.
class ProductOffer extends Equatable {
  final double forEach;
  final double freeQty;
  final double percent;

  const ProductOffer.freeGoods({required this.forEach, required this.freeQty}) : percent = 0;

  const ProductOffer.discount({required this.percent, this.forEach = 1}) : freeQty = 0;

  bool get isFreeGoods => freeQty > 0;

  @override
  List<Object?> get props => [forEach, freeQty, percent];
}

/// An offer on the whole invoice: [percent] % off once the order comes to [minAmount].
class InvoiceOffer extends Equatable {
  final double minAmount;
  final double percent;

  const InvoiceOffer({required this.minAmount, required this.percent});

  @override
  List<Object?> get props => [minAmount, percent];
}

class SoProduct extends Equatable {
  final int id;
  final String name;
  final String code;
  final int categoryId;

  /// Retail price of one piece.
  final double mrp;

  /// Trade price of one piece — what the outlet pays.
  final double tp;

  /// Pieces in the distributor's stock.
  final double stock;
  final List<SoPack> packs;
  final ProductOffer? offer;

  /// In the MSL (must-sell list): every outlet should get it.
  final bool msl;

  const SoProduct({
    required this.id,
    required this.name,
    required this.code,
    required this.categoryId,
    required this.mrp,
    required this.tp,
    required this.stock,
    required this.packs,
    this.offer,
    this.msl = false,
  });

  SoPack get basePack => packs.firstWhere((p) => p.isBase, orElse: () => packs.first);

  /// TP of one [pack].
  double tpFor(SoPack pack) => tp * pack.factor;

  /// How many of [pack] the stock covers.
  double stockIn(SoPack pack) => pack.factor == 0 ? stock : (stock / pack.factor).floorToDouble();

  @override
  List<Object?> get props => [id, name, code, categoryId, mrp, tp, stock, packs, offer, msl];
}

/// One line of the cart: [qty] of [product] in [pack].
class SoLine extends Equatable {
  final SoProduct product;
  final SoPack pack;
  final double qty;

  const SoLine({required this.product, required this.pack, required this.qty});

  double get pieces => qty * pack.factor;

  double get unitPrice => product.tpFor(pack);

  double get gross => unitPrice * qty;

  /// More than the stock holds.
  bool get overStock => pieces > product.stock;

  SoLine copyWith({SoPack? pack, double? qty}) => SoLine(product: product, pack: pack ?? this.pack, qty: qty ?? this.qty);

  @override
  List<Object?> get props => [product, pack, qty];
}

enum PaymentType { cash, credit }

enum SecondaryOrderStatus {
  /// Made offline: on the phone, sent by itself when online.
  savedOnPhone,

  /// Sent, waiting for the distributor to confirm.
  placed,

  /// Accepted; goods are being prepared.
  confirmed,

  /// The outlet got the goods.
  delivered,

  cancelled,
}

/// A secondary order as listed.
class SecondaryOrder extends Equatable {
  final int id;
  final String number;
  final Outlet outlet;
  final DateTime date;
  final DateTime deliveryDate;
  final SecondaryOrderStatus status;
  final PaymentType payment;
  final int lineCount;
  final double totalQty;
  final double gross;
  final double discount;
  final double net;
  final String note;

  const SecondaryOrder({
    required this.id,
    required this.number,
    required this.outlet,
    required this.date,
    required this.deliveryDate,
    required this.status,
    required this.payment,
    required this.lineCount,
    required this.totalQty,
    required this.gross,
    required this.discount,
    required this.net,
    this.note = '',
  });

  SecondaryOrder copyWith({SecondaryOrderStatus? status}) => SecondaryOrder(
    id: id,
    number: number,
    outlet: outlet,
    date: date,
    deliveryDate: deliveryDate,
    status: status ?? this.status,
    payment: payment,
    lineCount: lineCount,
    totalQty: totalQty,
    gross: gross,
    discount: discount,
    net: net,
    note: note,
  );

  @override
  List<Object?> get props => [id, number, outlet, date, deliveryDate, status, payment, lineCount, totalQty, gross, discount, net, note];
}

/// A line of a placed order.
class SecondaryOrderLine extends Equatable {
  final String productName;
  final String productCode;
  final String packName;
  final double qty;
  final double unitPrice;
  final double discount;

  /// Free pieces from a trade offer.
  final double freeQty;

  const SecondaryOrderLine({
    required this.productName,
    required this.productCode,
    required this.packName,
    required this.qty,
    required this.unitPrice,
    this.discount = 0,
    this.freeQty = 0,
  });

  double get gross => qty * unitPrice;

  double get net => gross - discount;

  @override
  List<Object?> get props => [productName, productCode, packName, qty, unitPrice, discount, freeQty];
}

/// A step of the order's life: placed, confirmed, delivered, cancelled — when, by whom, why.
class SecondaryOrderEvent extends Equatable {
  final SecondaryOrderStatus status;
  final DateTime at;
  final String by;
  final String note;

  const SecondaryOrderEvent({required this.status, required this.at, this.by = '', this.note = ''});

  @override
  List<Object?> get props => [status, at, by, note];
}

class SecondaryOrderDetail extends Equatable {
  final SecondaryOrder order;
  final List<SecondaryOrderLine> lines;

  /// Oldest first.
  final List<SecondaryOrderEvent> events;

  /// The invoice-wide discount (beyond the lines' own).
  final double invoiceDiscount;

  const SecondaryOrderDetail({
    required this.order,
    required this.lines,
    required this.events,
    this.invoiceDiscount = 0,
  });

  SecondaryOrderEvent? eventOf(SecondaryOrderStatus status) {
    for (final event in events) {
      if (event.status == status) return event;
    }
    return null;
  }

  @override
  List<Object?> get props => [order, lines, events, invoiceDiscount];
}
