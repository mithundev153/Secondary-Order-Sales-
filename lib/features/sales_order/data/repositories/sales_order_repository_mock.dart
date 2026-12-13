import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/core/network/network_status.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/domain/pricing/sales_order_math.dart';
import 'package:gbserp/features/sales_order/domain/repositories/sales_order_repository.dart';

/// Sample data for the sales order screens until the API is wired — shaped like the web's Sales
/// Orders (customers with balance and credit limit, pricelists, chemicals packed in IBC tanks and
/// drums, Draft → Sales Approval → Approved).
///
/// An order saved offline is kept "on the phone" and goes out the next time the orders load online,
/// the way the outbox will behave with the real API.
///
/// TODO(api): write `SalesOrderRepositoryImpl` on a remote datasource — save through
/// `OfflineFirst.submit` so it works offline — register it in `service_locator.dart` instead of
/// this, and delete this file. The screens don't change.
class SalesOrderRepositoryMock implements SalesOrderRepository {
  SalesOrderRepositoryMock({required NetworkStatus networkStatus, this.delay = const Duration(milliseconds: 400)})
    : _network = networkStatus;

  final NetworkStatus _network;

  /// Feels like a network call, so loading states can be seen and tuned.
  final Duration delay;

  // --- The form's choices ---------------------------------------------------------------------

  static const _channels = [
    OrderOption(id: 1, name: 'Auxiliary Corporate Local Sales Channel'),
    OrderOption(id: 2, name: 'Dyes Corporate Local Sales Channel'),
    OrderOption(id: 3, name: 'Export Sales Channel'),
  ];

  static const _types = [
    OrderType(id: 1, name: 'Cash(BDT-Local)'),
    OrderType(id: 2, name: 'Credit(BDT-Local)', isCredit: true),
    OrderType(id: 3, name: 'LC(USD-Foreign)'),
  ];

  static const _publicPricelist = Pricelist(
    id: 1,
    name: 'Public Pricelist (BDT)',
    prices: {103: 185, 104: 92, 105: 310, 106: 64, 107: 140},
  );
  static const _corporatePricelist = Pricelist(
    id: 2,
    name: 'Corporate Pricelist (BDT)',
    prices: {101: 24, 102: 12, 103: 176, 104: 88, 105: 298, 106: 60, 107: 132, 108: 215},
  );
  static const _exportPricelist = Pricelist(id: 3, name: 'Export Pricelist (USD)', currency: 'USD', prices: {103: 1.6, 105: 2.7});

  static const _pricelists = [_publicPricelist, _corporatePricelist, _exportPricelist];

  static const _deliveryModes = [
    OrderOption(id: 1, name: 'Company transport'),
    OrderOption(id: 2, name: 'Customer pickup'),
    OrderOption(id: 3, name: 'Third-party courier'),
  ];

  static const _operatingUnits = [
    OrderOption(id: 1, name: 'G2-HO'),
    OrderOption(id: 2, name: 'G2-Factory'),
    OrderOption(id: 3, name: 'G2-Chattogram'),
  ];

  static const _paymentTerms = [
    OrderOption(id: 1, name: 'Immediate payment'),
    OrderOption(id: 2, name: '15 days'),
    OrderOption(id: 3, name: '30 days'),
    OrderOption(id: 4, name: '45 days'),
  ];

  static const _options = SalesOrderOptions(
    salesChannels: _channels,
    types: _types,
    pricelists: _pricelists,
    deliveryModes: _deliveryModes,
    operatingUnits: _operatingUnits,
    paymentTerms: _paymentTerms,
  );

  // --- Customers ------------------------------------------------------------------------------

  static const _customers = [
    Customer(
      id: 7,
      code: 'AXC-0007',
      name: 'AARON DENIM LTD.',
      balance: 1046766.08,
      creditLimit: 1000,
      phone: '01711-500700',
      contactPerson: 'Md. Kamal Hossain',
      addresses: [
        CustomerAddress(id: 71, label: 'Head office', address: 'Plot 7, Road 2, Gulshan-1, Dhaka'),
        CustomerAddress(id: 72, label: 'Factory', address: 'Konabari, Gazipur'),
      ],
      salesChannelId: 1,
      pricelistId: 1,
      paymentTermId: 1,
    ),
    Customer(
      id: 12,
      code: 'AXC-0012',
      name: 'BEXIMCO TEXTILES LTD.',
      balance: 420000,
      creditLimit: 2500000,
      phone: '01819-221100',
      contactPerson: 'Farhana Akter',
      addresses: [
        CustomerAddress(id: 121, label: 'Head office', address: '17 Dhanmondi R/A, Dhaka'),
        CustomerAddress(id: 122, label: 'Dyeing unit', address: 'Sarabo, Kashimpur, Gazipur'),
      ],
      salesChannelId: 2,
      pricelistId: 2,
      paymentTermId: 3,
    ),
    Customer(
      id: 18,
      code: 'AXC-0018',
      name: 'SQUARE FASHIONS LTD.',
      balance: 185500,
      creditLimit: 800000,
      phone: '01713-445566',
      contactPerson: 'Rafiqul Islam',
      addresses: [CustomerAddress(id: 181, label: 'Factory', address: 'Valuka, Mymensingh')],
      salesChannelId: 1,
      pricelistId: 2,
      paymentTermId: 2,
    ),
    Customer(
      id: 23,
      code: 'AXC-0023',
      name: 'HA-MEEM DENIM LTD.',
      balance: 0,
      creditLimit: 1500000,
      phone: '01715-909090',
      contactPerson: 'Nazmul Haque',
      addresses: [
        CustomerAddress(id: 231, label: 'Head office', address: 'Tejgaon I/A, Dhaka'),
        CustomerAddress(id: 232, label: 'Factory', address: 'Ashulia, Savar'),
      ],
      salesChannelId: 2,
      pricelistId: 2,
      paymentTermId: 4,
    ),
    Customer(
      id: 31,
      code: 'DLR-0031',
      name: 'Rahman Chemical Traders',
      customerType: 'Dealer',
      balance: 96000,
      creditLimit: 100000,
      phone: '01617-303030',
      contactPerson: 'Abdur Rahman',
      addresses: [CustomerAddress(id: 311, label: 'Shop', address: '42 Mitford Road, Old Dhaka')],
      salesChannelId: 1,
      pricelistId: 1,
      paymentTermId: 2,
    ),
    Customer(
      id: 40,
      code: 'EXP-0040',
      name: 'Kolkata Dye House Pvt.',
      customerType: 'Export',
      phone: '+91 98300 12345',
      contactPerson: 'S. Banerjee',
      addresses: [CustomerAddress(id: 401, label: 'Warehouse', address: 'Howrah, West Bengal')],
      salesChannelId: 3,
      pricelistId: 3,
      paymentTermId: 4,
      region: RegionType.foreign,
    ),
  ];

  // --- Products -------------------------------------------------------------------------------

  static const _tank = PackingUnit(id: 1, name: '1000 Kg IBC Tank', size: 1000);
  static const _drum200 = PackingUnit(id: 2, name: '200 Kg Plastic Drum', size: 200);
  static const _drum120 = PackingUnit(id: 3, name: '120 Kg Plastic Drum', size: 120);
  static const _bag25 = PackingUnit(id: 4, name: '25 Kg Bag', size: 25);
  static const _bag50 = PackingUnit(id: 5, name: '50 Kg Bag', size: 50);
  static const _can30 = PackingUnit(id: 6, name: '30 Kg Can', size: 30);

  static const _products = [
    Product(
      id: 101,
      code: '01-027',
      name: 'Sequestering Agent (SAMSEQ USA) (47%, Local, 1000 Kg IBC Tank)',
      description: 'Sequestering Agent (SAMSEQ USA) (47%, Local, 1000 Kg IBC Tank)',
      packings: [_tank],
    ),
    Product(
      id: 102,
      code: '01-028',
      name: 'Sequestering Agent (SAMSEQ USA) (47%, Local, 200 Kg Plastic Drum)',
      description: 'Sequestering Agent (SAMSEQ USA) (47%, Local, 200 Kg Plastic Drum)',
      packings: [_drum200],
    ),
    Product(
      id: 103,
      code: '02-011',
      name: 'Wetting Agent (SAMWET 120)',
      description: 'Non-ionic wetting agent for pre-treatment',
      packings: [_drum120, _can30],
    ),
    Product(id: 104, code: '02-014', name: 'Soaping Agent (SAMSOAP LF)', description: 'Low-foam soaping agent', packings: [_drum120, _can30]),
    Product(
      id: 105,
      code: '03-002',
      name: 'Reactive Fixing Agent (SAMFIX ECO)',
      description: 'Formaldehyde-free fixing agent',
      packings: [_drum200, _can30],
    ),
    Product(id: 106, code: '04-001', name: 'Soda Ash Light', description: 'Sodium carbonate, 99.2%', packings: [_bag50]),
    Product(id: 107, code: '04-007', name: 'Caustic Soda Flakes', description: 'Sodium hydroxide, 98%', packings: [_bag25, _bag50]),
    Product(
      id: 108,
      code: '05-003',
      name: 'Enzyme Desizing Agent (SAMZYME DS)',
      description: 'Amylase desizing enzyme',
      uom: 'L',
      packings: [_drum200, _can30],
    ),
  ];

  // --- Orders ---------------------------------------------------------------------------------

  late final Map<int, SalesOrderDetail> _details = _seed();
  late final List<SalesOrder> _orders = [for (final d in _details.values) d.order]
    ..sort((a, b) => b.date.compareTo(a.date));
  late int _nextId = _orders.map((o) => o.id).fold(0, max) + 1;
  int _nextNumber = 26400;

  static Customer _customer(int id) => _customers.firstWhere((c) => c.id == id);
  static Product _product(int id) => _products.firstWhere((p) => p.id == id);
  static Pricelist _pricelist(int id) => _pricelists.firstWhere((p) => p.id == id);
  static OrderOption _option(List<OrderOption> list, int id) => list.firstWhere((o) => o.id == id);

  /// The header the form starts from for [customer].
  static OrderHeader _headerFor(Customer customer, {required DateTime at, OrderType? type, VatType? vat}) => OrderHeader(
    customer: customer,
    salesChannel: _option(_channels, customer.salesChannelId),
    type: type ?? _types.first,
    pricelist: _pricelist(customer.pricelistId),
    invoiceAddress: customer.addresses.firstOrNull,
    deliveryAddress: customer.addresses.lastOrNull,
    deliveryMode: _deliveryModes.first,
    operatingUnit: _operatingUnits.first,
    paymentTerm: _option(_paymentTerms, customer.paymentTermId),
    region: customer.region,
    vat: vat,
    expiration: DateTime(at.year, at.month, at.day + 30),
  );

  Map<int, SalesOrderDetail> _seed() {
    final random = Random(26);
    final now = DateTime.now();
    final details = <int, SalesOrderDetail>{};

    // (customer, days ago, status, type index, vat, [(product, qty, price or null = list price)])
    final seeds = <(int, int, SalesOrderStatus, int, VatType?, List<(int, double, double?)>)>[
      (7, 8, SalesOrderStatus.approved, 0, null, [(101, 200, 20), (102, 100, 10)]),
      (12, 1, SalesOrderStatus.salesApproval, 1, VatType.vat, [(103, 240, 170), (105, 400, null)]),
      (18, 2, SalesOrderStatus.draft, 0, null, [(107, 500, null), (106, 1000, 58)]),
      (23, 3, SalesOrderStatus.approved, 1, VatType.vat, [(108, 400, null), (104, 360, null)]),
      (31, 4, SalesOrderStatus.zonalApproval, 1, null, [(103, 120, 185), (107, 250, 135)]),
      (7, 6, SalesOrderStatus.cancelled, 0, null, [(105, 200, 280)]),
      (12, 10, SalesOrderStatus.approved, 1, VatType.vat, [(101, 2000, 24), (102, 600, 12)]),
      (40, 12, SalesOrderStatus.approved, 2, null, [(103, 1200, null), (105, 800, null)]),
      (23, 15, SalesOrderStatus.approved, 0, VatType.vat, [(106, 2000, null)]),
      (18, 20, SalesOrderStatus.approved, 1, null, [(104, 480, null), (108, 200, null)]),
      (31, 27, SalesOrderStatus.approved, 0, null, [(107, 300, null)]),
      (12, 34, SalesOrderStatus.approved, 1, VatType.vat, [(105, 600, null), (103, 360, null)]),
      (7, 41, SalesOrderStatus.approved, 0, null, [(101, 1000, 22)]),
      (23, 55, SalesOrderStatus.approved, 1, VatType.vat, [(108, 600, null), (106, 1500, null)]),
      (18, 70, SalesOrderStatus.approved, 1, null, [(107, 750, null)]),
      (12, 96, SalesOrderStatus.approved, 1, VatType.vat, [(101, 3000, 24)]),
      (31, 120, SalesOrderStatus.approved, 0, null, [(103, 240, null), (104, 240, null)]),
      (40, 150, SalesOrderStatus.approved, 2, null, [(105, 1000, null)]),
    ];

    for (final (i, (customerId, daysAgo, status, typeIndex, vat, items)) in seeds.indexed) {
      final customer = _customer(customerId);
      final date = now.subtract(Duration(days: daysAgo, hours: random.nextInt(8)));
      final header = _headerFor(customer, at: date, type: _types[typeIndex], vat: vat);
      final drafts = [
        for (final (productId, qty, price) in items)
          OrderLineDraft(
            product: _product(productId),
            qty: qty,
            packing: _product(productId).packings.first,
            unitPrice: price ?? header.pricelist!.priceOf(productId) ?? 0,
            commissionPercent: i.isEven ? 0 : 1,
          ),
      ];
      // Approved orders older than a few days have gone out, partly or in full.
      final shipped = status != SalesOrderStatus.approved
          ? 0.0
          : daysAgo > 30
          ? 1.0
          : daysAgo > 5
          ? 0.2 + random.nextInt(5) / 10
          : 0.0;
      details[i + 1] = _build(
        id: i + 1,
        number: 'SO-SSCL-DF-${date.year}-0${26361 + i}',
        header: header,
        drafts: drafts,
        date: date,
        status: status,
        shipped: shipped,
      );
    }
    return details;
  }

  SalesOrderDetail _build({
    required int id,
    required String number,
    required OrderHeader header,
    required List<OrderLineDraft> drafts,
    required DateTime date,
    required SalesOrderStatus status,
    double shipped = 0,
    bool savedOnPhone = false,
  }) {
    final totals = SalesOrderMath.totals(drafts, vat: header.vat);
    final causes = SalesOrderMath.causes(header, drafts, total: totals.total);
    final lines = [
      for (final d in drafts)
        SalesOrderLine(
          productCode: d.product.code,
          productName: d.product.name,
          description: d.product.description,
          qty: d.qty,
          delivered: (d.qty * shipped).roundToDouble(),
          invoiced: (d.qty * shipped).roundToDouble(),
          uom: d.product.uom,
          packing: d.packing?.name ?? '',
          unitPrice: d.unitPrice,
          listPrice: header.pricelist?.priceOf(d.product.id),
          commissionPercent: d.commissionPercent,
          commissionUnit: d.commissionUnit,
          discAmount: d.discAmount,
          finalDisc: d.finalDisc,
        ),
    ];
    final order = SalesOrder(
      id: id,
      number: number,
      customerCode: header.customer.code,
      customerName: header.customer.name,
      date: date,
      status: status,
      typeName: header.type?.name ?? '',
      lineCount: lines.length,
      totalQty: lines.fold(0.0, (s, line) => s + line.qty),
      deliveredQty: lines.fold(0.0, (s, line) => s + line.delivered),
      invoicedQty: lines.fold(0.0, (s, line) => s + line.invoiced),
      total: totals.total,
      causeCount: causes.length,
      savedOnPhone: savedOnPhone,
      currency: header.type?.currency ?? 'BDT',
      approvedAt: status == SalesOrderStatus.approved ? date.add(const Duration(hours: 3)) : null,
      deliveryAuth: switch (status) {
        SalesOrderStatus.approved when shipped > 0 => DeliveryAuthStatus.approved,
        SalesOrderStatus.approved => DeliveryAuthStatus.submitted,
        _ => DeliveryAuthStatus.none,
      },
      invoiceStatus: shipped >= 1
          ? SalesInvoiceStatus.invoiced
          : shipped > 0
          ? SalesInvoiceStatus.toInvoice
          : SalesInvoiceStatus.nothingToInvoice,
    );
    final at = date;
    return SalesOrderDetail(
      order: order,
      header: header,
      quotationDate: date,
      lines: lines,
      causes: causes,
      events: [
        SalesOrderEvent(status: SalesOrderStatus.draft, at: at, by: 'You'),
        if (status != SalesOrderStatus.draft)
          SalesOrderEvent(status: SalesOrderStatus.salesApproval, at: at.add(const Duration(minutes: 5)), by: 'You'),
        if (status == SalesOrderStatus.zonalApproval)
          SalesOrderEvent(status: SalesOrderStatus.zonalApproval, at: at.add(const Duration(hours: 2)), by: 'Head of Sales'),
        if (status == SalesOrderStatus.approved)
          SalesOrderEvent(status: SalesOrderStatus.approved, at: at.add(const Duration(hours: 3)), by: 'Head of Sales'),
        if (status == SalesOrderStatus.cancelled)
          SalesOrderEvent(
            status: SalesOrderStatus.cancelled,
            at: at.add(const Duration(hours: 5)),
            by: 'Head of Sales',
            note: 'Price not accepted — please re-quote.',
          ),
      ],
      taxable: totals.taxable,
      vatAmount: totals.vatAmount,
      total: totals.total,
      commission: totals.commission,
      documentCount: status == SalesOrderStatus.approved ? 1 : 0,
      invoiceCount: shipped > 0 ? (shipped >= 1 ? 2 : 1) : 0,
      piReference: header.type?.currency == 'USD' ? 'PI-SSCL-${date.year}-${(380 + id).toString().padLeft(6, '0')}' : '',
    );
  }

  // --- The repository ---------------------------------------------------------------------------

  @override
  Future<Either<Failure, List<Customer>>> getCustomers({String search = ''}) async {
    await Future<void>.delayed(delay);
    final query = search.trim().toLowerCase();
    return Right([
      for (final c in _customers)
        if (query.isEmpty || c.name.toLowerCase().contains(query) || c.code.toLowerCase().contains(query)) c,
    ]);
  }

  @override
  Future<Either<Failure, SalesOrderOptions>> getOptions() async {
    await Future<void>.delayed(delay);
    return const Right(_options);
  }

  @override
  Future<Either<Failure, List<Product>>> getProducts({String search = ''}) async {
    await Future<void>.delayed(delay);
    final query = search.trim().toLowerCase();
    return Right([
      for (final p in _products)
        if (query.isEmpty || p.name.toLowerCase().contains(query) || p.code.toLowerCase().contains(query)) p,
    ]);
  }

  @override
  Future<Either<Failure, SalesOrder>> save({
    required OrderHeader header,
    required List<OrderLineDraft> lines,
    required bool submit,
  }) async {
    await Future<void>.delayed(delay * 2);
    final kept = lines.where((line) => line.qty > 0).toList();
    if (kept.isEmpty) return const Left(ValidationFailure('Add at least one product'));

    final online = await _network.isOnline();
    final now = DateTime.now();
    final id = _nextId++;
    final detail = _build(
      id: id,
      number: 'SO-SSCL-DF-${now.year}-0${_nextNumber++}',
      header: header,
      drafts: kept,
      date: now,
      status: submit ? SalesOrderStatus.salesApproval : SalesOrderStatus.draft,
      savedOnPhone: !online,
    );
    _details[id] = detail;
    _orders.insert(0, detail.order);
    return Right(detail.order);
  }

  @override
  Future<Either<Failure, List<SalesOrder>>> getOrders() async {
    await Future<void>.delayed(delay);
    if (await _network.isOnline()) {
      // Back online: what was kept on the phone has gone out.
      for (var i = 0; i < _orders.length; i++) {
        if (_orders[i].savedOnPhone) _replace(_orders[i].id, (d) => d.order.copyWith(savedOnPhone: false));
      }
    }
    return Right(List.unmodifiable(_orders));
  }

  @override
  Future<Either<Failure, SalesOrderDetail>> getOrder(int id) async {
    await Future<void>.delayed(delay);
    final detail = _details[id];
    return detail == null ? const Left(ServerFailure('dioNotFound')) : Right(detail);
  }

  @override
  Future<Either<Failure, SalesOrderDetail>> submitDraft(int id) async {
    await Future<void>.delayed(delay * 2);
    final detail = _details[id];
    if (detail == null) return const Left(ServerFailure('dioNotFound'));
    if (detail.order.status != SalesOrderStatus.draft) {
      return const Left(ValidationFailure('Only a draft can be sent for approval'));
    }
    return Right(
      _replace(
        id,
        (d) => d.order.copyWith(status: SalesOrderStatus.salesApproval),
        event: SalesOrderEvent(status: SalesOrderStatus.salesApproval, at: DateTime.now(), by: 'You'),
      ),
    );
  }

  @override
  Future<Either<Failure, SalesOrderDetail>> cancelOrder(int id, {String reason = ''}) async {
    await Future<void>.delayed(delay * 2);
    final detail = _details[id];
    if (detail == null) return const Left(ServerFailure('dioNotFound'));
    final status = detail.order.status;
    if (status != SalesOrderStatus.draft && status != SalesOrderStatus.salesApproval) {
      return const Left(ValidationFailure('Only a draft or an order waiting for approval can be cancelled'));
    }
    return Right(
      _replace(
        id,
        (d) => d.order.copyWith(status: SalesOrderStatus.cancelled),
        event: SalesOrderEvent(status: SalesOrderStatus.cancelled, at: DateTime.now(), by: 'You', note: reason),
      ),
    );
  }

  SalesOrderDetail _replace(int id, SalesOrder Function(SalesOrderDetail) change, {SalesOrderEvent? event}) {
    final old = _details[id]!;
    final updated = SalesOrderDetail(
      order: change(old),
      header: old.header,
      quotationDate: old.quotationDate,
      lines: old.lines,
      causes: old.causes,
      events: [...old.events, ?event],
      taxable: old.taxable,
      vatAmount: old.vatAmount,
      total: old.total,
      commission: old.commission,
      documentCount: old.documentCount,
      invoiceCount: old.invoiceCount,
      piReference: old.piReference,
    );
    _details[id] = updated;
    _orders[_orders.indexWhere((o) => o.id == id)] = updated.order;
    return updated;
  }
}
