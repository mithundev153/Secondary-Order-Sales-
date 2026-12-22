import 'package:equatable/equatable.dart';

/// A named choice from the server: sales channel, delivery mode, operating unit, payment terms.
class OrderOption extends Equatable {
  final int id;
  final String name;

  /// What the choice belongs to, when that matters — for a sales channel, its functional units, so
  /// the form only offers the channels of the customer's functional units.
  final List<int> groups;

  /// For a sales channel: the customer type it is for ("Retail" / "Corporate") and its region
  /// (`local` / `foreign`); '' when not known.
  final String customerType;
  final String region;

  /// For a sales channel: its Sales Process (`sale.process.config`) asks for a document before
  /// the order can be submitted (`document_required`).
  final bool requiresDocuments;

  const OrderOption({
    required this.id,
    required this.name,
    this.groups = const [],
    this.customerType = '',
    this.region = '',
    this.requiresDocuments = false,
  });

  @override
  List<Object?> get props => [id, name, groups, customerType, region, requiresDocuments];
}

/// A file going with an order (a PO photo, a document): kept on the phone until the order reaches
/// the server.
class OrderAttachment extends Equatable {
  final String path;
  final String name;
  final int size;

  const OrderAttachment({required this.path, required this.name, required this.size});

  bool get isImage => RegExp(r'\.(jpe?g|png|webp|heic)$', caseSensitive: false).hasMatch(name);

  Map<String, dynamic> toJson() => {'path': path, 'name': name, 'size': size};

  static OrderAttachment fromJson(Map<dynamic, dynamic> json) =>
      OrderAttachment(path: '${json['path']}', name: '${json['name']}', size: (json['size'] as num?)?.toInt() ?? 0);

  @override
  List<Object?> get props => [path, name, size];
}

/// A salesperson of a manager's area: from the area's orders (any time, not cancelled).
class TeamMember extends Equatable {
  final int id;
  final String name;

  /// Orders in the area, all time.
  final int orders;
  final DateTime? lastOrder;

  const TeamMember({required this.id, required this.name, this.orders = 0, this.lastOrder});

  @override
  List<Object?> get props => [id, name, orders, lastOrder];
}

/// A file already on the order in Odoo (`ir.attachment`): what was uploaded with it, from the app
/// or the web.
class OrderDocument extends Equatable {
  final int id;
  final String name;
  final String mimetype;
  final int size;
  final DateTime? at;
  final String author;

  const OrderDocument({
    required this.id,
    required this.name,
    this.mimetype = '',
    this.size = 0,
    this.at,
    this.author = '',
  });

  bool get isImage =>
      mimetype.startsWith('image/') || RegExp(r'\.(jpe?g|png|webp|gif|heic)$', caseSensitive: false).hasMatch(name);

  bool get isPdf => mimetype == 'application/pdf' || name.toLowerCase().endsWith('.pdf');

  @override
  List<Object?> get props => [id, name, mimetype, size, at, author];
}

/// The order's type, e.g. "Cash(BDT-Local)". A credit type is checked against the customer's
/// credit limit.
class OrderType extends Equatable {
  final int id;
  final String name;
  final bool isCredit;

  const OrderType({required this.id, required this.name, this.isCredit = false});

  /// The order's currency, as the type names it: "L/C(USD-Local)" → USD, "Cash(BDT-Local)" → BDT.
  String get currency => currencyOfType(name);

  @override
  List<Object?> get props => [id, name, isCredit];
}

/// A price list: the agreed price of each product it covers, by product id. A product it does not
/// cover has no existing price — any price asked for it needs acceptance.
class Pricelist extends Equatable {
  final int id;
  final String name;
  final String currency;
  final Map<int, double> prices;

  const Pricelist({required this.id, required this.name, this.currency = 'BDT', this.prices = const {}});

  double? priceOf(int productId) => prices[productId];

  @override
  List<Object?> get props => [id, name, currency, prices];
}

enum RegionType { local, foreign }

enum VatType { vat, nonVat }

enum BondType { bonded, nonBonded }

/// A customer address (invoice or delivery).
class CustomerAddress extends Equatable {
  final int id;
  final String label;
  final String address;

  const CustomerAddress({required this.id, required this.label, required this.address});

  @override
  List<Object?> get props => [id, label, address];
}

/// A customer that can be sold to, with what the order form fills in from it.
class Customer extends Equatable {
  final int id;
  final String code;
  final String name;

  /// "Corporate", "Dealer", "Retail"…
  final String customerType;

  /// What the customer owes now, and how far they may go on credit.
  final double balance;
  final double creditLimit;
  final String phone;
  final String contactPerson;
  final List<CustomerAddress> addresses;
  final int salesChannelId;
  final int pricelistId;
  final int paymentTermId;
  final RegionType region;

  /// The functional units the customer buys under (Thinner, Auxiliary…), by id.
  final List<int> functionalUnitIds;

  const Customer({
    required this.id,
    required this.code,
    required this.name,
    this.customerType = 'Corporate',
    this.balance = 0,
    this.creditLimit = 0,
    this.phone = '',
    this.contactPerson = '',
    this.addresses = const [],
    required this.salesChannelId,
    required this.pricelistId,
    required this.paymentTermId,
    this.region = RegionType.local,
    this.functionalUnitIds = const [],
  });

  /// The same customer with the server's current balance and credit limit.
  Customer withCredit({required double balance, required double creditLimit}) => Customer(
    id: id,
    code: code,
    name: name,
    customerType: customerType,
    balance: balance,
    creditLimit: creditLimit,
    phone: phone,
    contactPerson: contactPerson,
    addresses: addresses,
    salesChannelId: salesChannelId,
    pricelistId: pricelistId,
    paymentTermId: paymentTermId,
    region: region,
    functionalUnitIds: functionalUnitIds,
  );

  /// Whether [channel] fits this customer: one of its functional units is the customer's (or
  /// either side names none).
  bool fits(OrderOption channel) =>
      functionalUnitIds.isEmpty || channel.groups.isEmpty || channel.groups.any(functionalUnitIds.contains);

  /// No customer picked yet: a new order's form starts on this.
  static const none = Customer(id: 0, code: '', name: '', customerType: '', salesChannelId: 0, pricelistId: 0, paymentTermId: 0);

  bool get isNone => id == 0;

  /// "[AXC-0007] AARON DENIM LTD."
  String get display => isNone ? '' : (code.isEmpty ? name : '[$code] $name');

  bool get overCreditLimit => creditLimit > 0 && balance > creditLimit;

  @override
  List<Object?> get props => [id, code, name, customerType, balance, creditLimit, phone, addresses, functionalUnitIds];
}

/// How a product is packed, e.g. "1000 Kg IBC Tank" holding 1000 of the product's unit.
class PackingUnit extends Equatable {
  final int id;
  final String name;
  final double size;

  const PackingUnit({required this.id, required this.name, required this.size});

  @override
  List<Object?> get props => [id, name, size];
}

class Product extends Equatable {
  final int id;
  final String code;
  final String name;
  final String description;

  /// The unit the quantity is counted in: "kg", "L", "Pcs".
  final String uom;
  final List<PackingUnit> packings;

  /// What can still be sold from stock now (on hand less what other orders hold), in [uom]; null
  /// when the product isn't stocked or Odoo didn't say.
  final double? freeQty;

  const Product({
    required this.id,
    required this.code,
    required this.name,
    this.description = '',
    this.uom = 'kg',
    this.packings = const [],
    this.freeQty,
  });

  /// "[01-027] Sequestering Agent …"
  String get display => code.isEmpty ? name : '[$code] $name';

  @override
  List<Object?> get props => [id, code, name, description, uom, packings, freeQty];
}

/// One line being written on the phone: the product, how much, and at what price, with the agent's
/// commission and any discount. The subtotal is what the customer pays for it.
class OrderLineDraft extends Equatable {
  final Product product;
  final double qty;
  final PackingUnit? packing;

  /// The price asked — the pricelist's when there is one, or what the rep typed.
  final double unitPrice;
  final double commissionPercent;

  /// Commission per unit of quantity.
  final double commissionUnit;

  /// Off this line, in money.
  final double discAmount;
  final double finalDisc;

  const OrderLineDraft({
    required this.product,
    this.qty = 0,
    this.packing,
    this.unitPrice = 0,
    this.commissionPercent = 0,
    this.commissionUnit = 0,
    this.discAmount = 0,
    this.finalDisc = 0,
  });

  double get gross => qty * unitPrice;
  double get subtotal => gross - discAmount - finalDisc;
  double get commission => gross * commissionPercent / 100 + qty * commissionUnit;

  /// How many packs the quantity makes, e.g. 0.2 of a 1000 kg tank.
  double? get packs => packing == null || packing!.size <= 0 ? null : qty / packing!.size;

  OrderLineDraft copyWith({
    double? qty,
    PackingUnit? Function()? packing,
    double? unitPrice,
    double? commissionPercent,
    double? commissionUnit,
    double? discAmount,
    double? finalDisc,
  }) => OrderLineDraft(
    product: product,
    qty: qty ?? this.qty,
    packing: packing != null ? packing() : this.packing,
    unitPrice: unitPrice ?? this.unitPrice,
    commissionPercent: commissionPercent ?? this.commissionPercent,
    commissionUnit: commissionUnit ?? this.commissionUnit,
    discAmount: discAmount ?? this.discAmount,
    finalDisc: finalDisc ?? this.finalDisc,
  );

  @override
  List<Object?> get props => [product, qty, packing, unitPrice, commissionPercent, commissionUnit, discAmount, finalDisc];
}

/// The order's header as filled in on the form.
class OrderHeader extends Equatable {
  final Customer customer;
  final OrderOption? salesChannel;
  final OrderType? type;
  final Pricelist? pricelist;
  final CustomerAddress? invoiceAddress;
  final CustomerAddress? deliveryAddress;
  final OrderOption? deliveryMode;
  final OrderOption? operatingUnit;
  final OrderOption? paymentTerm;
  final RegionType region;
  final VatType? vat;
  final BondType? bond;
  final bool demo;
  final DateTime expiration;
  final String poReference;
  final DateTime? poDate;
  final String note;

  /// The proforma invoice (PI) an L/C, TT or contract order is for; required on those.
  final OrderOption? pi;

  const OrderHeader({
    required this.customer,
    this.salesChannel,
    this.type,
    this.pricelist,
    this.invoiceAddress,
    this.deliveryAddress,
    this.deliveryMode,
    this.operatingUnit,
    this.paymentTerm,
    this.region = RegionType.local,
    this.vat,
    this.bond,
    this.demo = false,
    required this.expiration,
    this.poReference = '',
    this.poDate,
    this.note = '',
    this.pi,
  });

  /// L/C, TT or contract sales (by the type's name): a PI is required, as on the web.
  bool get needsPi => RegExp(r'l/c|\blc\b|\btt\b|contract', caseSensitive: false).hasMatch(type?.name ?? '');

  OrderHeader copyWith({
    Customer? customer,
    OrderOption? salesChannel,
    OrderType? type,
    Pricelist? pricelist,
    CustomerAddress? invoiceAddress,
    CustomerAddress? deliveryAddress,
    OrderOption? deliveryMode,
    OrderOption? operatingUnit,
    OrderOption? paymentTerm,
    RegionType? region,
    VatType? vat,
    BondType? bond,
    bool? demo,
    DateTime? expiration,
    String? poReference,
    DateTime? Function()? poDate,
    String? note,
    bool clearSalesChannel = false,
    OrderOption? Function()? pi,
  }) => OrderHeader(
    customer: customer ?? this.customer,
    salesChannel: clearSalesChannel ? null : salesChannel ?? this.salesChannel,
    type: type ?? this.type,
    pricelist: pricelist ?? this.pricelist,
    invoiceAddress: invoiceAddress ?? this.invoiceAddress,
    deliveryAddress: deliveryAddress ?? this.deliveryAddress,
    deliveryMode: deliveryMode ?? this.deliveryMode,
    operatingUnit: operatingUnit ?? this.operatingUnit,
    paymentTerm: paymentTerm ?? this.paymentTerm,
    region: region ?? this.region,
    vat: vat ?? this.vat,
    bond: bond ?? this.bond,
    demo: demo ?? this.demo,
    expiration: expiration ?? this.expiration,
    poReference: poReference ?? this.poReference,
    poDate: poDate != null ? poDate() : this.poDate,
    note: note ?? this.note,
    pi: pi != null ? pi() : this.pi,
  );

  @override
  List<Object?> get props => [
    pi,
    customer,
    salesChannel,
    type,
    pricelist,
    invoiceAddress,
    deliveryAddress,
    deliveryMode,
    operatingUnit,
    paymentTerm,
    region,
    vat,
    bond,
    demo,
    expiration,
    poReference,
    poDate,
    note,
  ];
}

/// Why an order needs a manager's acceptance before it is approved.
sealed class AcceptanceCause extends Equatable {
  const AcceptanceCause();
}

/// The pricelist has no price for the product; the order asks [requested].
class NoExistingPrice extends AcceptanceCause {
  final String product;
  final double requested;

  const NoExistingPrice({required this.product, required this.requested});

  @override
  List<Object?> get props => [product, requested];
}

/// The order asks less than the pricelist price.
class BelowListPrice extends AcceptanceCause {
  final String product;
  final double requested;
  final double listPrice;

  const BelowListPrice({required this.product, required this.requested, required this.listPrice});

  @override
  List<Object?> get props => [product, requested, listPrice];
}

/// On credit, the customer's balance with this order goes over their credit limit.
class CreditLimitExceeded extends AcceptanceCause {
  final double balanceAfter;
  final double creditLimit;

  const CreditLimitExceeded({required this.balanceAfter, required this.creditLimit});

  @override
  List<Object?> get props => [balanceAfter, creditLimit];
}

/// The server's own words on why the order waits for acceptance (one line of its note).
class ServerAcceptanceNote extends AcceptanceCause {
  final String text;

  const ServerAcceptanceNote(this.text);

  @override
  List<Object?> get props => [text];
}

/// Draft (saved, not sent) → Sales Approval (waiting for a manager) → Approved; or Cancelled.
/// "USD" when the order type's name says so ("L/C(USD-Local)"), else "BDT".
String currencyOfType(String typeName) => typeName.toUpperCase().contains('USD') ? 'USD' : 'BDT';

/// Draft → Sales Approval → (Zonal Approval, when the zone must agree too) → Approved; or Cancelled.
enum SalesOrderStatus { draft, salesApproval, zonalApproval, approved, cancelled }

/// The delivery authorisation ("DA Status" on the web): nothing yet, asked for, or given.
enum DeliveryAuthStatus { none, submitted, approved }

/// How far the order is invoiced.
enum SalesInvoiceStatus { nothingToInvoice, toInvoice, invoiced }

/// An order in a list.
class SalesOrder extends Equatable {
  final int id;

  /// "SO-SSCL-DF-2026-026361"
  final String number;
  final String customerCode;
  final String customerName;
  final DateTime date;
  final SalesOrderStatus status;
  final String typeName;
  final int lineCount;
  final double totalQty;
  final double deliveredQty;
  final double invoicedQty;
  final double total;

  /// Number of acceptance causes, for the "needs acceptance" mark.
  final int causeCount;

  /// Made offline; goes to the server by itself.
  final bool savedOnPhone;

  /// "BDT" or "USD", from the order type.
  final String currency;

  /// When it was approved; null before.
  final DateTime? approvedAt;

  /// When it was made, and last changed, on the server (null for one still on the phone).
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DeliveryAuthStatus deliveryAuth;
  final SalesInvoiceStatus invoiceStatus;

  /// The order's salesperson (Odoo's `user_id`): who in a zone sold it.
  final int? salespersonId;
  final String salespersonName;

  const SalesOrder({
    required this.id,
    required this.number,
    required this.customerCode,
    required this.customerName,
    required this.date,
    required this.status,
    this.typeName = '',
    this.lineCount = 0,
    this.totalQty = 0,
    this.deliveredQty = 0,
    this.invoicedQty = 0,
    this.total = 0,
    this.causeCount = 0,
    this.savedOnPhone = false,
    this.currency = 'BDT',
    this.approvedAt,
    this.createdAt,
    this.updatedAt,
    this.deliveryAuth = DeliveryAuthStatus.none,
    this.invoiceStatus = SalesInvoiceStatus.nothingToInvoice,
    this.salespersonId,
    this.salespersonName = '',
  });

  SalesOrder copyWith({SalesOrderStatus? status, bool? savedOnPhone, DateTime? approvedAt}) => SalesOrder(
    id: id,
    number: number,
    customerCode: customerCode,
    customerName: customerName,
    date: date,
    status: status ?? this.status,
    typeName: typeName,
    lineCount: lineCount,
    totalQty: totalQty,
    deliveredQty: deliveredQty,
    invoicedQty: invoicedQty,
    total: total,
    causeCount: causeCount,
    savedOnPhone: savedOnPhone ?? this.savedOnPhone,
    currency: currency,
    approvedAt: approvedAt ?? this.approvedAt,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deliveryAuth: deliveryAuth,
    invoiceStatus: invoiceStatus,
    salespersonId: salespersonId,
    salespersonName: salespersonName,
  );

  @override
  List<Object?> get props => [
    id,
    number,
    status,
    total,
    deliveredQty,
    invoicedQty,
    savedOnPhone,
    currency,
    approvedAt,
    createdAt,
    updatedAt,
    deliveryAuth,
    invoiceStatus,
    salespersonId,
  ];
}

/// A line of a saved order, with how much has gone out and been invoiced.
class SalesOrderLine extends Equatable {
  /// The product's server id (to order it again); null when unknown.
  final int? productId;
  final String productCode;
  final String productName;
  final String description;
  final double qty;
  final double delivered;
  final double invoiced;
  final String uom;
  final String packing;
  final double unitPrice;

  /// Null: the pricelist has no price for it.
  final double? listPrice;
  final double commissionPercent;
  final double commissionUnit;
  final double discAmount;
  final double finalDisc;

  /// A free product line a sales program (trade offer) added (Odoo: free_product / sale_type foc).
  final bool isFree;

  /// What Odoo wrote on the free line: "Free Product applied for …".
  final String offerNote;

  /// The line's Odoo id (for its Final Discount wizard); null for a line still on the phone.
  final int? id;

  /// A discount line a sales program added (Odoo: discount_product).
  final bool isOfferDiscount;

  /// Delivery: authorised (DA qty), blocked, still to schedule / scheduled.
  final double daQty;
  final double blockedQty;
  final double? scheduledQty;
  final double? pendingScheduleQty;

  /// Odoo's own checks on the line (shown red on the web): commission outside its tolerance,
  /// price not the approved one.
  final bool commissionOutOfRange;
  final bool priceNotApproved;

  const SalesOrderLine({
    this.productId,
    this.id,
    this.isOfferDiscount = false,
    this.daQty = 0,
    this.blockedQty = 0,
    this.scheduledQty,
    this.pendingScheduleQty,
    this.commissionOutOfRange = false,
    this.priceNotApproved = false,
    required this.productCode,
    required this.productName,
    this.description = '',
    required this.qty,
    this.delivered = 0,
    this.invoiced = 0,
    this.uom = '',
    this.packing = '',
    required this.unitPrice,
    this.listPrice,
    this.commissionPercent = 0,
    this.commissionUnit = 0,
    this.discAmount = 0,
    this.finalDisc = 0,
    this.isFree = false,
    this.offerNote = '',
  });

  double get gross => qty * unitPrice;
  double get subtotal => gross - discAmount - finalDisc;

  /// The asked price is not the pricelist's (no price, or below it): shown in red. A free line is
  /// meant to cost nothing.
  bool get priceNeedsAcceptance => !isFree && !isOfferDiscount && (listPrice == null || unitPrice < listPrice!);

  @override
  List<Object?> get props => [productCode, qty, delivered, invoiced, unitPrice, listPrice, discAmount, finalDisc, isFree];
}

/// One step of an order's history.
class SalesOrderEvent extends Equatable {
  final SalesOrderStatus status;
  final DateTime at;
  final String by;
  final String note;

  const SalesOrderEvent({required this.status, required this.at, this.by = '', this.note = ''});

  @override
  List<Object?> get props => [status, at, by, note];
}

/// Everything on one order's page.
class SalesOrderDetail extends Equatable {
  final SalesOrder order;
  final OrderHeader header;
  final DateTime quotationDate;
  final List<SalesOrderLine> lines;
  final List<AcceptanceCause> causes;
  final List<SalesOrderEvent> events;
  final double taxable;
  final double vatAmount;
  final double total;
  final double commission;
  final int documentCount;
  final int invoiceCount;

  /// The proforma invoice of an L/C order ("PI Ref. No."); empty when there is none.
  final String piReference;

  /// How far the goods have gone, in the server's words ("Partially Delivered"); empty when it
  /// doesn't say.
  final String deliveryStatus;

  /// How many delivery orders (transfers) the order has.
  final int deliveryCount;

  /// Billed so far, and still to bill; null when the server doesn't say.
  final double? amountInvoiced;
  final double? amountToInvoice;

  /// From the order's posted invoices: paid so far, and still owed on them; null when it has none.
  final double? amountPaid;
  final double? amountDue;

  /// The sales programs (trade offers) whose rewards the order's lines got.
  final List<String> appliedPrograms;

  /// Delivery Authorization status in the server's words ("Approved"); '' when none.
  final String daStatus;

  /// The L/C of an L/C order ("LC Ref. No."); '' when none.
  final String lcReference;

  /// The order's Sales Type (cash / credit_sales / lc_sales / tt_sales / contract_sales).
  final String salesType;

  const SalesOrderDetail({
    required this.order,
    required this.header,
    required this.quotationDate,
    required this.lines,
    this.causes = const [],
    this.events = const [],
    required this.taxable,
    this.vatAmount = 0,
    required this.total,
    this.commission = 0,
    this.documentCount = 0,
    this.invoiceCount = 0,
    this.piReference = '',
    this.deliveryStatus = '',
    this.deliveryCount = 0,
    this.amountInvoiced,
    this.amountToInvoice,
    this.amountPaid,
    this.amountDue,
    this.appliedPrograms = const [],
    this.daStatus = '',
    this.lcReference = '',
    this.salesType = '',
  });

  SalesOrderEvent? eventOf(SalesOrderStatus status) {
    for (final event in events.reversed) {
      if (event.status == status) return event;
    }
    return null;
  }

  @override
  List<Object?> get props => [order, header, lines, causes, events, total];
}

/// The choices the order form offers, loaded once.
class SalesOrderOptions extends Equatable {
  final List<OrderOption> salesChannels;
  final List<OrderType> types;
  final List<Pricelist> pricelists;
  final List<OrderOption> deliveryModes;
  final List<OrderOption> operatingUnits;
  final List<OrderOption> paymentTerms;

  const SalesOrderOptions({
    this.salesChannels = const [],
    this.types = const [],
    this.pricelists = const [],
    this.deliveryModes = const [],
    this.operatingUnits = const [],
    this.paymentTerms = const [],
  });

  @override
  List<Object?> get props => [salesChannels, types, pricelists, deliveryModes, operatingUnits, paymentTerms];
}

/// One unpaid customer invoice.
class DueInvoice extends Equatable {
  final int id;
  final String number;
  final DateTime? date;
  final DateTime? dueDate;
  final double total;

  /// Still to be paid.
  final double due;
  final String currency;

  const DueInvoice({
    required this.id,
    required this.number,
    this.date,
    this.dueDate,
    required this.total,
    required this.due,
    this.currency = 'BDT',
  });

  /// Days past the due date (0 when not due yet, or no due date).
  int daysLate(DateTime today) {
    final due = dueDate;
    if (due == null) return 0;
    final days = DateTime(today.year, today.month, today.day).difference(DateTime(due.year, due.month, due.day)).inDays;
    return days > 0 ? days : 0;
  }

  @override
  List<Object?> get props => [id, number, date, dueDate, total, due, currency];
}

/// What a customer owes: their unpaid invoices, by how late, and their last payment.
class CustomerDues extends Equatable {
  final List<DueInvoice> invoices;
  final DateTime? lastPaymentDate;
  final double? lastPaymentAmount;

  const CustomerDues({this.invoices = const [], this.lastPaymentDate, this.lastPaymentAmount});

  double get totalDue => invoices.fold(0.0, (sum, i) => sum + i.due);

  /// Due amounts by days late: not due yet, 1–30, 31–60, 61–90, over 90.
  List<double> buckets(DateTime today) {
    final out = List<double>.filled(5, 0);
    for (final i in invoices) {
      final late = i.daysLate(today);
      final at = late == 0 ? 0 : late <= 30 ? 1 : late <= 60 ? 2 : late <= 90 ? 3 : 4;
      out[at] += i.due;
    }
    return out;
  }

  double overdue(DateTime today) => invoices.where((i) => i.daysLate(today) > 0).fold(0.0, (sum, i) => sum + i.due);

  @override
  List<Object?> get props => [invoices, lastPaymentDate, lastPaymentAmount];
}

/// A customer with when they last ordered and how often.
class CustomerActivity extends Equatable {
  final Customer customer;

  /// Their latest order (not cancelled); null when they never ordered.
  final DateTime? lastOrder;
  final int orderCount;

  const CustomerActivity({required this.customer, this.lastOrder, this.orderCount = 0});

  /// Days since the last order; null when never ordered.
  int? daysSince(DateTime today) {
    final last = lastOrder;
    if (last == null) return null;
    return DateTime(today.year, today.month, today.day).difference(DateTime(last.year, last.month, last.day)).inDays;
  }

  @override
  List<Object?> get props => [customer, lastOrder, orderCount];
}

/// A line Odoo added on its own in the form (a sales program's free product).
class OrderSuggestionLine extends Equatable {
  final int productId;
  final double qty;
  final double price;

  const OrderSuggestionLine({required this.productId, required this.qty, required this.price});

  @override
  List<Object?> get props => [productId, qty, price];
}

/// What Odoo's web form fills in after a change. A null field: Odoo left it as it was.
class OrderSuggestion extends Equatable {
  final int? pricelistId;
  final int? paymentTermId;
  final int? invoiceAddressId;
  final int? deliveryAddressId;
  final int? typeId;
  final int? salesChannelId;
  final int? operatingUnitId;
  final double? balance;
  final double? creditLimit;

  /// The sales programs that apply to the order now; null when Odoo didn't say.
  final List<int>? programIds;

  /// Each line's unit price, by product id.
  final Map<int, double> prices;

  /// Each line's other values Odoo filled in (commission, discounts, packing), by product id.
  final Map<int, OdooLineValues> lineValues;
  final List<OrderSuggestionLine> extraLines;

  const OrderSuggestion({
    this.pricelistId,
    this.paymentTermId,
    this.invoiceAddressId,
    this.deliveryAddressId,
    this.typeId,
    this.salesChannelId,
    this.operatingUnitId,
    this.balance,
    this.creditLimit,
    this.programIds,
    this.prices = const {},
    this.lineValues = const {},
    this.extraLines = const [],
  });

  @override
  List<Object?> get props => [
    pricelistId,
    paymentTermId,
    invoiceAddressId,
    deliveryAddressId,
    typeId,
    salesChannelId,
    operatingUnitId,
    balance,
    creditLimit,
    programIds,
    prices,
    lineValues,
    extraLines,
  ];
}

/// A sales program (trade offer) from Odoo's `sales.program`.
class SalesProgram extends Equatable {
  final int id;
  final String name;
  final DateTime? until;

  /// Functional unit (Adhesive…) and customer type (Retail…) it is for.
  final String unit;
  final String customerType;

  /// Rewards with free products (else a discount).
  final bool freeProduct;

  /// Made for this customer by name (else for an area / everyone).
  final bool forThisCustomer;

  /// Its rules: which product, how many, what reward.
  final List<ProgramReward> rewards;

  const SalesProgram({
    required this.id,
    required this.name,
    this.until,
    this.unit = '',
    this.customerType = '',
    this.freeProduct = false,
    this.forThisCustomer = false,
    this.rewards = const [],
  });

  /// The program's rules for [productId].
  Iterable<ProgramReward> rewardsFor(int productId) => rewards.where((r) => r.productIds.contains(productId));

  @override
  List<Object?> get props => [id, name, until, unit, customerType, freeProduct, forThisCustomer, rewards];
}

/// One rule of a sales program (`sales.program.reward.line`): buy [productIds], at least [minQty],
/// and for each [eachQty] get [giftQty] of [freeProductName] free (at most [maxFree]); or a
/// discount.
class ProgramReward extends Equatable {
  final List<int> productIds;
  final String productName;
  final double minQty;
  final double eachQty;
  final double giftQty;
  final int? freeProductId;
  final String freeProductName;
  final double maxFree;
  final bool isFreeProduct;
  final double discountPercent;
  final double discountAmount;
  final String uom;

  const ProgramReward({
    required this.productIds,
    this.productName = '',
    this.minQty = 0,
    this.eachQty = 0,
    this.giftQty = 0,
    this.freeProductId,
    this.freeProductName = '',
    this.maxFree = 0,
    this.isFreeProduct = true,
    this.discountPercent = 0,
    this.discountAmount = 0,
    this.uom = '',
  });

  /// How many free for [qty] bought: nothing under the minimum; else [giftQty] for each
  /// [eachQty] (or the minimum), at most [maxFree].
  double freeFor(double qty) {
    if (!isFreeProduct || giftQty <= 0 || qty < minQty || qty <= 0) return 0;
    final each = eachQty > 0 ? eachQty : minQty;
    if (each <= 0) return 0;
    final free = (qty / each).floorToDouble() * giftQty;
    return maxFree > 0 && free > maxFree ? maxFree : free;
  }

  @override
  List<Object?> get props => [productIds, minQty, eachQty, giftQty, freeProductId, maxFree, isFreeProduct, discountPercent, discountAmount];
}

/// One line's values as Odoo's form fills them in; null: Odoo left it.
class OdooLineValues extends Equatable {
  final double? price;
  final double? commissionPercent;
  final double? commissionUnit;
  final double? discAmount;
  final double? finalDisc;
  final int? packingId;

  const OdooLineValues({
    this.price,
    this.commissionPercent,
    this.commissionUnit,
    this.discAmount,
    this.finalDisc,
    this.packingId,
  });

  @override
  List<Object?> get props => [price, commissionPercent, commissionUnit, discAmount, finalDisc, packingId];
}

/// A product's approved sales price, from Odoo's custom price list (`product.sale.history.line`,
/// module gbs_product_sales_pricelist): per functional unit and customer type, for one customer or
/// all, optionally per payment term.
class ApprovedPrice extends Equatable {
  final int productId;
  final double price;

  /// The most discount allowed on it (0: none set).
  final double maxDiscount;
  final double commissionPerUnit;

  /// Made for this customer by name (else for every customer of the type).
  final bool forCustomer;
  final DateTime? approvedOn;

  /// Prices approved for one packing unit (packing id → price), when they differ by packing.
  final Map<int, double> packingPrices;

  const ApprovedPrice({
    required this.productId,
    required this.price,
    this.maxDiscount = 0,
    this.commissionPerUnit = 0,
    this.forCustomer = false,
    this.approvedOn,
    this.packingPrices = const {},
  });

  /// The price for a line in [packingId]: that packing's own when approved, else the general one.
  double priceFor(int? packingId) => (packingId == null ? null : packingPrices[packingId]) ?? price;

  @override
  List<Object?> get props => [productId, price, maxDiscount, commissionPerUnit, forCustomer, approvedOn, packingPrices];
}

/// What Odoo's form does when one field of a line changes: the line's values after its onchange,
/// and the warning the web shows as a dialog (e.g. commission without a unit price).
class LineChange extends Equatable {
  final OdooLineValues values;
  final String? warningTitle;
  final String? warningMessage;

  /// Odoo's checks on the line (red on the web): commission outside its tolerance (+/-), unit
  /// price not the approved one.
  final bool commissionOutOfRange;
  final bool priceNotApproved;

  const LineChange({
    required this.values,
    this.warningTitle,
    this.warningMessage,
    this.commissionOutOfRange = false,
    this.priceNotApproved = false,
  });

  bool get hasWarning => (warningMessage ?? '').trim().isNotEmpty;

  @override
  List<Object?> get props => [values, warningTitle, warningMessage, commissionOutOfRange, priceNotApproved];
}

/// A line field the rep can change, as the line editor names it.
enum LineField { product, qty, price, commissionPercent, commissionUnit, discAmount, finalDisc, packing }

/// One entry of an order's log (Odoo's chatter): a message or note, or tracked changes.
class OrderMessage extends Equatable {
  final DateTime at;
  final String author;

  /// The text, without HTML.
  final String body;

  /// Changes Odoo tracked: "Status: To Submit → Sales Approval".
  final List<String> changes;
  final bool isNote;

  const OrderMessage({required this.at, this.author = '', this.body = '', this.changes = const [], this.isNote = false});

  @override
  List<Object?> get props => [at, author, body, changes, isNote];
}

/// How the order-level Discount wizard (`sale.order.discount`) applies: a % on every line, a %
/// on the whole order (as a discount line), or a fixed amount.
enum OrderDiscountKind { linePercent, orderPercent, amount }
