import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/core/network/network_status.dart';
import 'package:secondary_sales/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:secondary_sales/features/secondary_order/domain/pricing/so_pricing.dart';
import 'package:secondary_sales/features/secondary_order/domain/repositories/secondary_order_repository.dart';

/// Sample data for the secondary order screens until the API is wired.
///
/// An order made offline is kept as "Saved on phone" and becomes "Placed" the next time the
/// orders load online — the way the outbox will behave with the real API.
///
/// TODO(api): write `SecondaryOrderRepositoryImpl` on a remote datasource (outlets, products,
/// trade offers, orders) — submit through `OfflineFirst.submit` so it works offline — register it
/// in `service_locator.dart` instead of this, and delete this file. The screens don't change.
class SecondaryOrderRepositoryMock implements SecondaryOrderRepository {
  SecondaryOrderRepositoryMock({required NetworkStatus networkStatus, this.delay = const Duration(milliseconds: 400)})
    : _network = networkStatus;

  final NetworkStatus _network;

  /// Feels like a network call, so loading states can be seen and tuned.
  final Duration delay;

  static const _pcs = SoPack(id: 1, name: 'Pcs', factor: 1);
  static const _box = SoPack(id: 2, name: 'Box (12)', factor: 12);
  static const _case = SoPack(id: 3, name: 'Case (24)', factor: 24);

  static const _outlets = [
    Outlet(id: 1, name: 'Rahim Store', code: 'OUT-1001', owner: 'Abdur Rahim', phone: '01711-223344', address: 'House 12, Road 3, Mirpur-10', market: 'Mirpur-10', due: 4200),
    Outlet(id: 2, name: 'Karim Traders', code: 'OUT-1002', owner: 'Karim Uddin', phone: '01812-556677', address: 'Shop 4, Kazipara Bazar', market: 'Kazipara'),
    Outlet(id: 3, name: 'Maa Departmental', code: 'OUT-1003', owner: 'Salma Begum', phone: '01913-889900', address: '23 Senpara Parbata', market: 'Mirpur-10', due: 1250),
    Outlet(id: 4, name: 'Bismillah Shop', code: 'OUT-1004', owner: 'Jalal Ahmed', phone: '01615-112233', address: 'Pallabi Main Road', market: 'Pallabi'),
    Outlet(id: 5, name: 'New Dhaka Store', code: 'OUT-1005', owner: 'Hasan Ali', phone: '01716-445566', address: 'Block C, Mirpur-11', market: 'Mirpur-11', due: 8900),
    Outlet(id: 6, name: 'Shapla Mart', code: 'OUT-1006', owner: 'Rokeya Khatun', phone: '01517-778899', address: 'Shewrapara Bus Stand', market: 'Shewrapara'),
    Outlet(id: 7, name: 'Friends Corner', code: 'OUT-1007', owner: 'Tanvir Hossain', phone: '01818-990011', address: 'Agargaon Taltola', market: 'Agargaon'),
    Outlet(id: 8, name: 'Al-Amin Grocery', code: 'OUT-1008', owner: 'Al-Amin', phone: '01719-334455', address: 'Kafrul Bazar', market: 'Kafrul'),
  ];

  static const _categories = [
    SoCategory(id: 1, name: 'Beverages', productCount: 4),
    SoCategory(id: 2, name: 'Snacks', productCount: 4),
    SoCategory(id: 3, name: 'Personal care', productCount: 3),
    SoCategory(id: 4, name: 'Home care', productCount: 3),
  ];

  static const _products = [
    SoProduct(id: 101, name: 'Mango Juice 250ml', code: 'BV-001', categoryId: 1, mrp: 30, tp: 26, stock: 480, packs: [_pcs, _case], offer: ProductOffer.freeGoods(forEach: 24, freeQty: 2), msl: true),
    SoProduct(id: 102, name: 'Orange Drink 500ml', code: 'BV-002', categoryId: 1, mrp: 45, tp: 39.5, stock: 240, packs: [_pcs, _case]),
    SoProduct(id: 103, name: 'Drinking Water 1L', code: 'BV-003', categoryId: 1, mrp: 20, tp: 17, stock: 600, packs: [_pcs, _box, _case], msl: true),
    SoProduct(id: 104, name: 'Energy Drink 250ml', code: 'BV-004', categoryId: 1, mrp: 60, tp: 52, stock: 18, packs: [_pcs, _case], offer: ProductOffer.discount(percent: 5, forEach: 12)),
    SoProduct(id: 201, name: 'Potato Chips 40g', code: 'SN-001', categoryId: 2, mrp: 20, tp: 17.5, stock: 360, packs: [_pcs, _box], offer: ProductOffer.freeGoods(forEach: 12, freeQty: 1), msl: true),
    SoProduct(id: 202, name: 'Cream Biscuit 75g', code: 'SN-002', categoryId: 2, mrp: 15, tp: 13, stock: 720, packs: [_pcs, _box]),
    SoProduct(id: 203, name: 'Salted Peanuts 100g', code: 'SN-003', categoryId: 2, mrp: 35, tp: 30, stock: 0, packs: [_pcs, _box]),
    SoProduct(id: 204, name: 'Chocolate Wafer 30g', code: 'SN-004', categoryId: 2, mrp: 10, tp: 8.6, stock: 300, packs: [_pcs, _box], offer: ProductOffer.discount(percent: 3)),
    SoProduct(id: 301, name: 'Herbal Soap 100g', code: 'PC-001', categoryId: 3, mrp: 55, tp: 48, stock: 144, packs: [_pcs, _box], msl: true),
    SoProduct(id: 302, name: 'Shampoo Sachet 6ml', code: 'PC-002', categoryId: 3, mrp: 5, tp: 4.3, stock: 1200, packs: [_pcs, _box], offer: ProductOffer.freeGoods(forEach: 12, freeQty: 1)),
    SoProduct(id: 303, name: 'Toothpaste 100g', code: 'PC-003', categoryId: 3, mrp: 95, tp: 84, stock: 60, packs: [_pcs, _box]),
    SoProduct(id: 401, name: 'Dish Wash Liquid 500ml', code: 'HC-001', categoryId: 4, mrp: 110, tp: 97, stock: 96, packs: [_pcs, _box]),
    SoProduct(id: 402, name: 'Detergent Powder 1kg', code: 'HC-002', categoryId: 4, mrp: 160, tp: 142, stock: 120, packs: [_pcs, _box], offer: ProductOffer.discount(percent: 4, forEach: 6)),
    SoProduct(id: 403, name: 'Floor Cleaner 1L', code: 'HC-003', categoryId: 4, mrp: 145, tp: 128, stock: 36, packs: [_pcs, _box]),
  ];

  static const _invoiceOffers = [
    InvoiceOffer(minAmount: 5000, percent: 2),
    InvoiceOffer(minAmount: 15000, percent: 3),
  ];

  /// Orders "on the server" (newest first) and their details.
  late final List<SecondaryOrder> _orders = _seedOrders();
  final Map<int, SecondaryOrderDetail> _details = {};

  static const _distributor = 'Distributor';

  List<SecondaryOrder> _seedOrders() {
    final random = Random(11);
    final now = DateTime.now();
    final orders = <SecondaryOrder>[];
    for (var i = 0; i < 22; i++) {
      final id = 200 - i;
      final date = DateTime(now.year, now.month, now.day, 9 + i % 8, (i * 17) % 60).subtract(Duration(days: i * 8));
      final status = switch (i) {
        0 || 1 => SecondaryOrderStatus.placed,
        2 || 3 => SecondaryOrderStatus.confirmed,
        6 || 13 => SecondaryOrderStatus.cancelled,
        _ => SecondaryOrderStatus.delivered,
      };
      final outlet = _outlets[random.nextInt(_outlets.length)];
      final picked = [..._products.where((p) => p.stock > 0)]..shuffle(random);
      final lines = [
        for (final product in picked.take(3 + random.nextInt(5)))
          SoLine(
            product: product,
            pack: product.packs[random.nextInt(product.packs.length)],
            qty: (1 + random.nextInt(10)).toDouble(),
          ),
      ];
      final detail = _detailFor(
        id: id,
        outlet: outlet,
        date: date,
        status: status,
        lines: lines,
        payment: i % 3 == 0 ? PaymentType.credit : PaymentType.cash,
        note: i == 0 ? 'Deliver before 11 am.' : '',
      );
      _details[id] = detail;
      orders.add(detail.order);
    }
    return orders;
  }

  SecondaryOrderDetail _detailFor({
    required int id,
    required Outlet outlet,
    required DateTime date,
    required SecondaryOrderStatus status,
    required List<SoLine> lines,
    required PaymentType payment,
    DateTime? deliveryDate,
    String note = '',
  }) {
    final pricing = SoPricingCalculator.price(lines, invoiceOffers: _invoiceOffers);
    final order = SecondaryOrder(
      id: id,
      number: 'SO/${date.year}/${id.toString().padLeft(5, '0')}',
      outlet: outlet,
      date: date,
      deliveryDate: deliveryDate ?? date.add(const Duration(days: 1)),
      status: status,
      payment: payment,
      lineCount: lines.length,
      totalQty: lines.fold(0.0, (sum, l) => sum + l.qty),
      gross: pricing.gross,
      discount: pricing.discount,
      net: pricing.net,
      note: note,
    );
    return SecondaryOrderDetail(
      order: order,
      lines: [
        for (final priced in pricing.lines)
          SecondaryOrderLine(
            productName: priced.line.product.name,
            productCode: priced.line.product.code,
            packName: priced.line.pack.name,
            qty: priced.line.qty,
            unitPrice: priced.line.unitPrice,
            discount: priced.discount,
            freeQty: priced.freeQty,
          ),
      ],
      events: _eventsFor(order),
      invoiceDiscount: pricing.invoiceDiscount,
    );
  }

  static List<SecondaryOrderEvent> _eventsFor(SecondaryOrder order) {
    final placed = SecondaryOrderEvent(status: SecondaryOrderStatus.placed, at: order.date, by: 'You');
    final confirmedAt = order.date.add(const Duration(hours: 3));
    return switch (order.status) {
      SecondaryOrderStatus.savedOnPhone => [
        SecondaryOrderEvent(status: SecondaryOrderStatus.savedOnPhone, at: order.date, by: 'You'),
      ],
      SecondaryOrderStatus.placed => [placed],
      SecondaryOrderStatus.confirmed => [
        placed,
        SecondaryOrderEvent(status: SecondaryOrderStatus.confirmed, at: confirmedAt, by: _distributor),
      ],
      SecondaryOrderStatus.delivered => [
        placed,
        SecondaryOrderEvent(status: SecondaryOrderStatus.confirmed, at: confirmedAt, by: _distributor),
        SecondaryOrderEvent(status: SecondaryOrderStatus.delivered, at: order.deliveryDate.add(const Duration(hours: 11)), by: 'Delivery man'),
      ],
      SecondaryOrderStatus.cancelled => [
        placed,
        SecondaryOrderEvent(
          status: SecondaryOrderStatus.cancelled,
          at: confirmedAt,
          by: _distributor,
          note: 'Outlet asked to hold the order.',
        ),
      ],
    };
  }

  @override
  Future<Either<Failure, List<Outlet>>> getOutlets({String search = ''}) async {
    await Future<void>.delayed(delay);
    final query = search.trim().toLowerCase();
    return Right([
      for (final outlet in _outlets)
        if (query.isEmpty ||
            '${outlet.name} ${outlet.code} ${outlet.owner} ${outlet.market}'.toLowerCase().contains(query))
          outlet,
    ]);
  }

  @override
  Future<Either<Failure, List<SoCategory>>> getCategories() async {
    await Future<void>.delayed(delay);
    return const Right(_categories);
  }

  @override
  Future<Either<Failure, List<SoProduct>>> getProducts({int? categoryId, String search = ''}) async {
    await Future<void>.delayed(delay);
    final query = search.trim().toLowerCase();
    return Right([
      for (final product in _products)
        if ((categoryId == null || product.categoryId == categoryId) &&
            (query.isEmpty || product.name.toLowerCase().contains(query) || product.code.toLowerCase().contains(query)))
          product,
    ]);
  }

  @override
  Future<Either<Failure, List<InvoiceOffer>>> getInvoiceOffers() async => const Right(_invoiceOffers);

  @override
  Future<Either<Failure, SecondaryOrder>> submit({
    required Outlet outlet,
    required List<SoLine> lines,
    required PaymentType payment,
    required DateTime deliveryDate,
    String note = '',
  }) async {
    await Future<void>.delayed(delay * 2);
    if (lines.isEmpty) return const Left(ValidationFailure('Add at least one product'));
    final over = lines.where((l) => l.overStock).toList();
    if (over.isNotEmpty) return Left(ValidationFailure('Not enough stock: ${over.first.product.name}'));

    final online = await _network.isOnline();
    final detail = _detailFor(
      id: _orders.first.id + 1,
      outlet: outlet,
      date: DateTime.now(),
      status: online ? SecondaryOrderStatus.placed : SecondaryOrderStatus.savedOnPhone,
      lines: lines,
      payment: payment,
      deliveryDate: deliveryDate,
      note: note,
    );
    _details[detail.order.id] = detail;
    _orders.insert(0, detail.order);
    return Right(detail.order);
  }

  @override
  Future<Either<Failure, List<SecondaryOrder>>> getOrders() async {
    await Future<void>.delayed(delay);
    // Online again: what was saved on the phone goes out.
    if (await _network.isOnline()) {
      for (var i = 0; i < _orders.length; i++) {
        if (_orders[i].status != SecondaryOrderStatus.savedOnPhone) continue;
        final order = _orders[i].copyWith(status: SecondaryOrderStatus.placed);
        _orders[i] = order;
        final old = _details[order.id]!;
        _details[order.id] = SecondaryOrderDetail(
          order: order,
          lines: old.lines,
          events: [...old.events, SecondaryOrderEvent(status: SecondaryOrderStatus.placed, at: DateTime.now(), by: 'You')],
          invoiceDiscount: old.invoiceDiscount,
        );
      }
    }
    return Right(List.unmodifiable(_orders));
  }

  @override
  Future<Either<Failure, SecondaryOrderDetail>> getOrder(int id) async {
    await Future<void>.delayed(delay);
    final detail = _details[id];
    return detail == null ? const Left(ServerFailure('dioNotFound')) : Right(detail);
  }

  @override
  Future<Either<Failure, SecondaryOrderDetail>> cancelOrder(int id, {String reason = ''}) async {
    await Future<void>.delayed(delay * 2);
    final detail = _details[id];
    if (detail == null) return const Left(ServerFailure('dioNotFound'));
    final status = detail.order.status;
    if (status != SecondaryOrderStatus.placed && status != SecondaryOrderStatus.savedOnPhone) {
      return const Left(ValidationFailure('Only an order not confirmed yet can be cancelled'));
    }

    final order = detail.order.copyWith(status: SecondaryOrderStatus.cancelled);
    final cancelled = SecondaryOrderDetail(
      order: order,
      lines: detail.lines,
      events: [
        ...detail.events,
        SecondaryOrderEvent(status: SecondaryOrderStatus.cancelled, at: DateTime.now(), by: 'You', note: reason),
      ],
      invoiceDiscount: detail.invoiceDiscount,
    );
    _details[id] = cancelled;
    _orders[_orders.indexWhere((o) => o.id == id)] = order;
    return Right(cancelled);
  }
}
