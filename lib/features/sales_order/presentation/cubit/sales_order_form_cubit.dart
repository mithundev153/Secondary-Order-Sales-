import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart' show Either;
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/sales_order/data/datasources/order_draft_store.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/domain/pricing/sales_order_math.dart';
import 'package:gbserp/features/sales_order/domain/repositories/sales_order_repository.dart';

class SalesOrderFormState extends Equatable {
  final OrderHeader header;
  final SalesOrderOptions options;
  final bool loading;
  final Failure? failure;

  /// The order's lines, one per product, in the order they were added.
  final List<OrderLineDraft> lines;

  /// The product catalogue for the "Add product" sheet.
  final List<Product> products;
  final String productSearch;
  final bool loadingProducts;

  final bool saving;
  final Failure? saveFailure;

  /// Files going with the order (PO photo, documents).
  final List<OrderAttachment> attachments;

  /// The customer's balance and credit limit are being fetched from the server.
  final bool loadingCredit;

  /// Unit prices Odoo worked out for this customer, pricelist and quantity, by product id.
  final Map<int, double> odooPrices;

  /// The approved prices (Odoo's custom price list) for this customer, functional unit, customer
  /// type and payment term, by product id.
  final Map<int, ApprovedPrice> approved;

  /// The sales programs (trade offers) running for the customer, and those Odoo applies to this
  /// order now.
  final List<SalesProgram> programs;
  final List<int> appliedPrograms;

  const SalesOrderFormState({
    required this.header,
    this.options = const SalesOrderOptions(),
    this.loading = false,
    this.failure,
    this.lines = const [],
    this.products = const [],
    this.productSearch = '',
    this.loadingProducts = false,
    this.saving = false,
    this.saveFailure,
    this.attachments = const [],
    this.loadingCredit = false,
    this.odooPrices = const {},
    this.approved = const {},
    this.programs = const [],
    this.appliedPrograms = const [],
  });

  /// The sales channels that fit the order's customer (their functional units); all before one
  /// is picked.
  List<OrderOption> get channels => [for (final c in options.salesChannels) if (header.customer.fits(c)) c];

  SalesOrderTotals get totals => SalesOrderMath.totals(lines, vat: header.vat);

  List<AcceptanceCause> get causes =>
      SalesOrderMath.causes(header, lines, total: totals.total, priceOf: (id) => approved[id]?.price ?? odooPrices[id]);

  /// The price for [product]: the approved price (Odoo's custom price list) for this customer,
  /// else Odoo's onchange price when it gave one (> 0), else the pricelist's fixed price; null
  /// when there is none.
  double? listPriceOf(Product product) =>
      approved[product.id]?.price ??
      switch (odooPrices[product.id]) {
        final p? when p > 0 => p,
        _ => null,
      } ??
      header.pricelist?.priceOf(product.id);

  OrderLineDraft? lineOf(int productId) => lines.where((line) => line.product.id == productId).firstOrNull;

  /// What still has to be filled in before the order can be saved; empty when it is ready.
  List<SalesOrderFormMissing> get missing => [
    if (header.customer.isNone) SalesOrderFormMissing.customer,
    // A choice is required only when the server offers some (a field it lacks can't block saving).
    if (header.salesChannel == null && options.salesChannels.isNotEmpty) SalesOrderFormMissing.salesChannel,
    // A channel of another functional unit: Odoo would refuse the order ("Sales process not
    // configured…").
    if (header.salesChannel != null && !header.customer.fits(header.salesChannel!)) SalesOrderFormMissing.salesChannel,
    if (header.type == null && options.types.isNotEmpty) SalesOrderFormMissing.type,
    if (header.pricelist == null && options.pricelists.isNotEmpty) SalesOrderFormMissing.pricelist,
    if (header.vat == null) SalesOrderFormMissing.vat,
    if (header.bond == null) SalesOrderFormMissing.bond,
    if (!lines.any((line) => line.qty > 0)) SalesOrderFormMissing.lines,
    if (lines.any((line) => line.qty > 0 && line.unitPrice <= 0)) SalesOrderFormMissing.price,
  ];

  SalesOrderFormState copyWith({
    OrderHeader? header,
    SalesOrderOptions? options,
    bool? loading,
    Failure? Function()? failure,
    List<OrderLineDraft>? lines,
    List<Product>? products,
    String? productSearch,
    bool? loadingProducts,
    bool? saving,
    Failure? Function()? saveFailure,
    List<OrderAttachment>? attachments,
    bool? loadingCredit,
    Map<int, double>? odooPrices,
    Map<int, ApprovedPrice>? approved,
    List<SalesProgram>? programs,
    List<int>? appliedPrograms,
  }) => SalesOrderFormState(
    header: header ?? this.header,
    options: options ?? this.options,
    loading: loading ?? this.loading,
    failure: failure != null ? failure() : this.failure,
    lines: lines ?? this.lines,
    products: products ?? this.products,
    productSearch: productSearch ?? this.productSearch,
    loadingProducts: loadingProducts ?? this.loadingProducts,
    saving: saving ?? this.saving,
    saveFailure: saveFailure != null ? saveFailure() : this.saveFailure,
    attachments: attachments ?? this.attachments,
    loadingCredit: loadingCredit ?? this.loadingCredit,
    odooPrices: odooPrices ?? this.odooPrices,
    approved: approved ?? this.approved,
    programs: programs ?? this.programs,
    appliedPrograms: appliedPrograms ?? this.appliedPrograms,
  );

  @override
  List<Object?> get props => [
    header,
    options,
    loading,
    failure,
    lines,
    products,
    productSearch,
    loadingProducts,
    saving,
    saveFailure,
    attachments,
    loadingCredit,
      odooPrices,
      approved,
      programs,
      appliedPrograms,
  ];
}

/// A field the order cannot be saved without.
enum SalesOrderFormMissing { customer, salesChannel, type, pricelist, vat, bond, lines, price }

/// A new sales order, the way the web's "New" opens it: the form first, the customer picked on it
/// ([setCustomer], which fills in what the customer decides), the lines, and saving it as a draft
/// or for sales approval. Given a [customer], the form starts on it.
///
/// **Auto-save:** once [watchDraft] is on, every change is kept on the phone ([OrderDraftStore])
/// half a second later, so nothing is lost to a call or a crash; [restoreDraft] brings it back.
class SalesOrderFormCubit extends Cubit<SalesOrderFormState> {
  SalesOrderFormCubit(SalesOrderRepository repository, {Customer? customer, OrderDraftStore? drafts})
    : this._(repository, customer ?? Customer.none, drafts);

  SalesOrderFormCubit._(this._repository, Customer customer, this._drafts)
    : super(
        SalesOrderFormState(
          header: OrderHeader(
            customer: customer,
            region: customer.region,
            // The web asks for these; the form starts on the usual answers.
            vat: VatType.nonVat,
            bond: BondType.nonBonded,
            invoiceAddress: customer.addresses.firstOrNull,
            deliveryAddress: customer.addresses.lastOrNull,
            expiration: _inDays(30),
          ),
          loading: true,
        ),
      );

  final SalesOrderRepository _repository;
  final OrderDraftStore? _drafts;
  int _productRequest = 0;

  bool _watchDraft = false;
  Timer? _draftDelay;

  /// The fields changed since Odoo was last asked (as the web form names them), and the wait
  /// before asking: typing a quantity sends one question, not one per key.
  final Set<String> _changed = {};
  Timer? _syncDelay;
  int _syncRun = 0;

  /// What Odoo last filled in per line, to tell its values from the rep's.
  final Map<int, OdooLineValues> _odooLines = {};

  /// The order's customer's unpaid invoices and last payment.
  Future<Either<Failure, CustomerDues>> dues() => _repository.getDues(state.header.customer);

  // --- Draft (auto-save) ---------------------------------------------------------------------

  /// The draft kept from an earlier visit, if any.
  Future<Map<String, dynamic>?> savedDraft() async => _drafts?.load();

  /// From now on every change is saved as the draft.
  void watchDraft() => _watchDraft = true;

  /// Forgets the draft (the order was discarded) and stops saving.
  Future<void> discardDraft() async {
    _watchDraft = false;
    _draftDelay?.cancel();
    await _drafts?.clear();
  }

  @override
  void onChange(Change<SalesOrderFormState> change) {
    super.onChange(change);
    if (!_watchDraft || _drafts == null) return;
    final before = change.currentState;
    final now = change.nextState;
    if (before.header == now.header && before.lines == now.lines && before.attachments == now.attachments) return;
    _draftDelay?.cancel();
    _draftDelay = Timer(const Duration(milliseconds: 500), _saveDraft);
  }

  Future<void> _saveDraft() async {
    final s = state;
    if (s.header.customer.isNone && s.lines.isEmpty) {
      await _drafts?.clear();
      return;
    }
    await _drafts?.save(OrderDraftStore.encode(s.header, s.lines, s.attachments));
  }

  /// Puts a kept draft back on the form: its customer, choices, products and files. Call after
  /// [start].
  void restoreDraft(Map<String, dynamic> draft) {
    final customer = OrderDraftStore.customerOf(draft);
    if (!customer.isNone) setCustomer(customer);
    final options = state.options;
    int? id(String key) => draft[key] is int ? draft[key] as int : null;
    T? byId<T>(List<T> list, int? wanted, int Function(T) idOf) =>
        wanted == null ? null : list.where((e) => idOf(e) == wanted).firstOrNull;
    final channel = byId(options.salesChannels, id('channel'), (o) => o.id);
    final addresses = state.header.customer.addresses;

    emit(
      state.copyWith(
        header: state.header.copyWith(
          salesChannel: channel != null && state.header.customer.fits(channel) ? channel : null,
          type: byId(options.types, id('type'), (t) => t.id),
          pricelist: byId(options.pricelists, id('pricelist'), (p) => p.id),
          deliveryMode: byId(options.deliveryModes, id('deliveryMode'), (o) => o.id),
          operatingUnit: byId(options.operatingUnits, id('operatingUnit'), (o) => o.id),
          paymentTerm: byId(options.paymentTerms, id('paymentTerm'), (o) => o.id),
          invoiceAddress: byId(addresses, id('invoiceAddress'), (a) => a.id),
          deliveryAddress: byId(addresses, id('deliveryAddress'), (a) => a.id),
          region: RegionType.values.where((r) => r.name == draft['region']).firstOrNull,
          vat: VatType.values.where((v) => v.name == draft['vat']).firstOrNull,
          bond: BondType.values.where((b) => b.name == draft['bond']).firstOrNull,
          demo: draft['demo'] == true,
          expiration: DateTime.tryParse('${draft['expiration']}'),
          poReference: '${draft['poReference'] ?? ''}',
          poDate: () => DateTime.tryParse('${draft['poDate']}'),
          note: '${draft['note'] ?? ''}',
        ),
        attachments: [
          for (final a in (draft['attachments'] as List? ?? const []))
            if (a is Map && File('${a['path']}').existsSync()) OrderAttachment.fromJson(a),
        ],
      ),
    );

    unawaited(_loadApproved());
    for (final line in (draft['lines'] as List? ?? const [])) {
      if (line is! Map || line['productId'] is! int) continue;
      num n(String k) => line[k] is num ? line[k] as num : 0;
      final pid = line['productId'] as int;
      final product = state.products.where((p) => p.id == pid).firstOrNull ??
          Product(
            id: pid,
            code: '${line['code'] ?? ''}',
            name: '${line['name'] ?? ''}',
            description: '${line['description'] ?? ''}',
            uom: '${line['uom'] ?? ''}',
          );
      putLine(
        OrderLineDraft(
          product: product,
          qty: n('qty').toDouble(),
          packing: product.packings.where((p) => p.name == line['packing']).firstOrNull,
          unitPrice: n('unitPrice').toDouble(),
          commissionPercent: n('commissionPercent').toDouble(),
          commissionUnit: n('commissionUnit').toDouble(),
          discAmount: n('discAmount').toDouble(),
          finalDisc: n('finalDisc').toDouble(),
        ),
      );
    }
  }

  static DateTime _inDays(int days) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + days);
  }

  /// Loads the form's choices and fills in what the customer decides, then the catalogue.
  Future<void> start() async {
    emit(state.copyWith(loading: true, failure: () => null));
    final result = await _repository.getOptions();
    if (isClosed) return;
    result.fold((failure) => emit(state.copyWith(loading: false, failure: () => failure)), (options) {
      emit(
        state.copyWith(
          loading: false,
          options: options,
          header: state.header.copyWith(
            type: state.header.type ?? options.types.firstOrNull,
            deliveryMode: state.header.deliveryMode ?? options.deliveryModes.firstOrNull,
            operatingUnit: state.header.operatingUnit ?? options.operatingUnits.firstOrNull,
          ),
        ),
      );
      final customer = state.header.customer;
      if (!customer.isNone) setCustomer(customer);
    });
    await loadProducts();
  }

  /// "Order again": fills the form from an earlier order — its sales channel, type, pricelist,
  /// delivery mode, operating unit, payment terms, VAT / bonded and every product with its
  /// quantity, commission and discount. Prices come from today's pricelist when it has one (else
  /// the old price). Not copied: PO reference and date, note, documents — they are this order's
  /// own. Call after [start]; the customer is already the earlier order's.
  void repeatFrom(SalesOrderDetail earlier) {
    final options = state.options;
    final old = earlier.header;
    T? same<T>(List<T> list, T? value) => value == null ? null : list.where((e) => e == value).firstOrNull;
    T? sameId<T>(List<T> list, int? id, int Function(T) idOf) =>
        id == null ? null : list.where((e) => idOf(e) == id).firstOrNull;

    final channel = sameId(options.salesChannels, old.salesChannel?.id, (o) => o.id);
    emit(
      state.copyWith(
        header: state.header.copyWith(
          salesChannel: channel != null && state.header.customer.fits(channel) ? channel : null,
          type: sameId(options.types, old.type?.id, (t) => t.id),
          pricelist: sameId(options.pricelists, old.pricelist?.id, (p) => p.id),
          deliveryMode: sameId(options.deliveryModes, old.deliveryMode?.id, (o) => o.id),
          operatingUnit: sameId(options.operatingUnits, old.operatingUnit?.id, (o) => o.id),
          paymentTerm: sameId(options.paymentTerms, old.paymentTerm?.id, (o) => o.id),
          vat: old.vat,
          bond: old.bond,
          region: old.region,
        ),
      ),
    );
    if (same(options.pricelists, state.header.pricelist) case final pricelist?) setPricelist(pricelist);
    unawaited(_loadApproved());

    for (final line in earlier.lines) {
      final id = line.productId;
      if (id == null || line.qty <= 0) continue;
      final product = state.products.where((p) => p.id == id).firstOrNull ??
          Product(id: id, code: line.productCode, name: line.productName, description: line.description, uom: line.uom);
      putLine(
        OrderLineDraft(
          product: product,
          qty: line.qty,
          packing: product.packings.where((p) => p.name == line.packing).firstOrNull,
          unitPrice: state.listPriceOf(product) ?? line.unitPrice,
          commissionPercent: line.commissionPercent,
          commissionUnit: line.commissionUnit,
          discAmount: line.discAmount,
          finalDisc: line.finalDisc,
        ),
      );
    }
  }

  // --- Header ---------------------------------------------------------------------------------

  /// A change made on the form. Like the web form, a change Odoo reacts to (type, payment terms,
  /// sales channel, region, operating unit, pricelist) is sent to Odoo, which fills in what
  /// follows from it (pricelist, payment terms, prices…).
  void update(OrderHeader Function(OrderHeader header) change) {
    final before = state.header;
    final after = change(before);
    emit(state.copyWith(header: after));
    if (before.salesChannel?.id != after.salesChannel?.id ||
        before.paymentTerm?.id != after.paymentTerm?.id ||
        before.type?.id != after.type?.id) {
      unawaited(_loadApproved());
    }
    _sync([
      if (before.type?.id != after.type?.id) 'type_id',
      if (before.paymentTerm?.id != after.paymentTerm?.id) 'payment_term_id',
      if (before.salesChannel?.id != after.salesChannel?.id) 'sale_channel_id',
      if (before.region != after.region) 'region_type',
      if (before.operatingUnit?.id != after.operatingUnit?.id) 'operating_unit_id',
      if (before.deliveryAddress?.id != after.deliveryAddress?.id) 'partner_shipping_id',
    ]);
  }

  /// The customers for the Customer dropdown, searched by name or code ('' for the first list).
  Future<List<Customer>> searchCustomers(String query) async {
    // As the web form: only customers of the order's region.
    final result = await _repository.getCustomers(search: query, region: state.header.region);
    return result.fold((failure) => throw failure, (customers) => customers);
  }

  /// The order's customer, picked (or changed) on the form: their region and addresses, and their
  /// sales channel, pricelist and payment terms where the form offers them. What was chosen by hand
  /// (type, VAT, bonded, dates, note) stays, and so do the lines — moved onto the new pricelist.
  ///
  /// The sales channel must be one of the customer's functional units: the one picked stays if it
  /// fits, else the only fitting one is picked, else none. Then the customer's credit is fetched.
  void setCustomer(Customer customer) {
    final h = state.header;
    final options = state.options;
    T? byId<T>(List<T> list, int id, int Function(T) idOf) => list.where((e) => idOf(e) == id).firstOrNull;
    final fitting = [for (final c in options.salesChannels) if (customer.fits(c)) c];
    final channel = switch (h.salesChannel) {
      final picked? when customer.fits(picked) => picked,
      _ when fitting.length == 1 => fitting.single,
      _ => byId(fitting, customer.salesChannelId, (o) => o.id),
    };

    emit(
      state.copyWith(
        header: OrderHeader(
          customer: customer,
          salesChannel: channel,
          type: h.type,
          pricelist: h.pricelist,
          invoiceAddress: customer.addresses.firstOrNull,
          deliveryAddress: customer.addresses.lastOrNull,
          deliveryMode: h.deliveryMode,
          operatingUnit: h.operatingUnit,
          paymentTerm: byId(options.paymentTerms, customer.paymentTermId, (o) => o.id) ?? h.paymentTerm,
          region: customer.region,
          vat: h.vat,
          bond: h.bond,
          demo: h.demo,
          expiration: h.expiration,
          poReference: h.poReference,
          poDate: h.poDate,
          note: h.note,
        ),
      ),
    );
    if (byId(options.pricelists, customer.pricelistId, (p) => p.id) case final pricelist?) {
      _usePricelist(pricelist);
    }
    _clearOdooPrices();
    emit(state.copyWith(programs: const [], appliedPrograms: const []));
    _refreshCredit(customer);
    // The web form's onchange on the customer: Odoo fills pricelist, payment terms, addresses and
    // prices by its own rules (type, currency, custom pricelists); and the customer's offers.
    _sync(['partner_id']);
    unawaited(_loadPrograms(customer));
    unawaited(_loadApproved());
  }

  int _approvedRun = 0;

  /// The approved prices for the order's customer, functional unit (from the sales channel),
  /// customer type, payment term and currency; lines still at the automatic price take them.
  Future<void> _loadApproved() async {
    final h = state.header;
    final unitId = h.salesChannel?.groups.firstOrNull ?? h.customer.functionalUnitIds.firstOrNull;
    if (h.customer.isNone || unitId == null) {
      if (state.approved.isNotEmpty) emit(state.copyWith(approved: const {}));
      return;
    }
    final channelName = (h.salesChannel?.name ?? '').toLowerCase();
    final type = channelName.contains('retail')
        ? 'retail'
        : channelName.contains('corporate')
        ? 'corporate'
        : h.customer.customerType.toLowerCase();
    final run = ++_approvedRun;
    final result = await _repository.approvedPrices(
      customer: h.customer,
      unitId: unitId,
      customerType: type,
      paymentTermId: h.paymentTerm?.id,
      currency: h.type?.currency,
    );
    if (isClosed || run != _approvedRun || state.header.customer.id != h.customer.id) return;
    result.fold((_) {}, (prices) {
      final before = state;
      emit(
        state.copyWith(
          approved: prices,
          lines: [
            for (final line in state.lines)
              if (prices[line.product.id] case final a?
                  when line.unitPrice <= 0 || line.unitPrice == before.listPriceOf(line.product))
                line.copyWith(
                  unitPrice: a.priceFor(line.packing?.id),
                  commissionUnit: line.commissionUnit == 0 && a.commissionPerUnit > 0 ? a.commissionPerUnit : null,
                )
              else
                line,
          ],
        ),
      );
    });
  }

  Future<void> _loadPrograms(Customer customer, {List<int> ids = const []}) async {
    final result = await _repository.programsFor(customer: customer, ids: ids);
    if (isClosed || state.header.customer.id != customer.id) return;
    result.fold((_) {}, (found) {
      final known = {for (final p in state.programs) p.id: p};
      for (final p in found) {
        known[p.id] = p;
      }
      emit(state.copyWith(programs: known.values.toList()));
    });
  }

  /// The server's own balance and credit limit for [customer] (its credit rules), put on the
  /// order's customer when it is still the same one.
  Future<void> _refreshCredit(Customer customer) async {
    emit(state.copyWith(loadingCredit: true));
    final result = await _repository.refreshCredit(customer);
    if (isClosed) return;
    result.fold(
      (_) => emit(state.copyWith(loadingCredit: false)),
      (fresh) {
        if (state.header.customer.id != customer.id) return emit(state.copyWith(loadingCredit: false));
        emit(state.copyWith(loadingCredit: false, header: state.header.copyWith(customer: fresh)));
      },
    );
  }

  /// Adds a file (a photo just taken, or one picked) to go with the order.
  void addAttachment(OrderAttachment file) {
    if (state.attachments.any((a) => a.path == file.path)) return;
    emit(state.copyWith(attachments: [...state.attachments, file]));
  }

  void removeAttachment(OrderAttachment file) =>
      emit(state.copyWith(attachments: [for (final a in state.attachments) if (a != file) a]));

  /// The user picked a pricelist: the lines move onto it, and Odoo works out their prices.
  void setPricelist(Pricelist pricelist) {
    _usePricelist(pricelist);
    _clearOdooPrices();
    _sync(['pricelist_id']);
  }

  /// A new pricelist moves the lines still at the old list price onto the new one.
  void _usePricelist(Pricelist pricelist) {
    final old = state.header.pricelist;
    emit(
      state.copyWith(
        header: state.header.copyWith(pricelist: pricelist),
        lines: [
          for (final line in state.lines)
            switch ((old?.priceOf(line.product.id), pricelist.priceOf(line.product.id))) {
              (final was?, final now?) when line.unitPrice == was => line.copyWith(unitPrice: now),
              (null, final now?) when line.unitPrice <= 0 => line.copyWith(unitPrice: now),
              _ => line,
            },
        ],
      ),
    );
  }

  // --- Lines ----------------------------------------------------------------------------------

  /// A new line for [product]: its first packing, the pricelist's price (or nothing to type).
  OrderLineDraft newLine(Product product) =>
      state.lineOf(product.id) ??
      OrderLineDraft(
        product: product,
        packing: product.packings.firstOrNull,
        unitPrice: state.listPriceOf(product) ?? 0,
        commissionUnit: state.approved[product.id]?.commissionPerUnit ?? 0,
      );

  /// Adds the line, or replaces the product's line.
  void putLine(OrderLineDraft line) {
    final index = state.lines.indexWhere((existing) => existing.product.id == line.product.id);
    final lines = [...state.lines];
    if (index < 0) {
      lines.add(line);
    } else {
      lines[index] = line;
    }
    emit(state.copyWith(lines: lines));
    _sync(['order_line']);
  }

  // --- Odoo's onchange (as the web form) ------------------------------------------------------

  /// Odoo's onchange for [line] after the rep changed [field]: what the web fills in (final
  /// discount from commission and discount…) and the warning it shows.
  Future<LineChange?> lineChange(OrderLineDraft line, LineField field) =>
      _repository.lineChange(header: state.header, line: line, changed: field);

  /// [line] as Odoo's form would fill it in for this order now: unit price, commission, discounts
  /// and packing, for the line editor to show before the rep types anything. Null when Odoo can't
  /// be asked (offline, no customer): the editor keeps what it has.
  Future<OdooLineValues?> autoFill(OrderLineDraft line) async {
    if (state.header.customer.isNone || line.qty <= 0) return null;
    final others = [for (final x in state.lines) if (x.product.id != line.product.id) x];
    final s = await _repository.suggest(header: state.header, lines: [...others, line], changed: const ['order_line']);
    final v = s?.lineValues[line.product.id];
    final a = state.approved[line.product.id];
    if (v == null && a == null) return null;
    double? positive(double? x) => x != null && x > 0 ? x : null;
    // The approved price wins; Odoo's onchange price only when it has one.
    return OdooLineValues(
      price: a?.priceFor(line.packing?.id) ?? positive(v?.price),
      commissionPercent: positive(v?.commissionPercent),
      commissionUnit: positive(v?.commissionUnit) ?? positive(a?.commissionPerUnit),
      discAmount: positive(v?.discAmount),
      finalDisc: positive(v?.finalDisc),
      packingId: v?.packingId,
    );
  }

  void _sync(Iterable<String> changed) {
    final names = changed.toList();
    if (names.isEmpty || state.header.customer.isNone) return;
    _changed.addAll(names);
    _syncDelay?.cancel();
    _syncDelay = Timer(const Duration(milliseconds: 500), _runSync);
  }

  /// Sends the whole order and what changed to Odoo's onchange, and puts back what Odoo fills in.
  /// Offline Odoo can't be asked: the phone's pricelist prices stay.
  Future<void> _runSync() async {
    final changed = [..._changed];
    _changed.clear();
    final run = ++_syncRun;
    final asked = state;
    final s = await _repository.suggest(header: asked.header, lines: asked.lines, changed: changed);
    // A newer question went out, or the customer changed meanwhile: this answer is stale.
    if (isClosed || s == null || run != _syncRun || state.header.customer.id != asked.header.customer.id) return;
    _apply(s);
  }

  void _apply(OrderSuggestion s) {
    final options = state.options;
    T? byId<T>(List<T> list, int? id, int Function(T) idOf) =>
        id == null ? null : list.where((e) => idOf(e) == id).firstOrNull;
    var h = state.header;
    final addresses = h.customer.addresses;

    // The header Odoo filled in (only what it answered).
    if (s.pricelistId case final id? when id != h.pricelist?.id) {
      final pricelist = byId(options.pricelists, id, (p) => p.id);
      if (pricelist != null) {
        _usePricelist(pricelist);
        h = state.header;
      }
    }
    h = h.copyWith(
      paymentTerm: byId(options.paymentTerms, s.paymentTermId, (o) => o.id) ?? h.paymentTerm,
      invoiceAddress: byId(addresses, s.invoiceAddressId, (a) => a.id) ?? h.invoiceAddress,
      deliveryAddress: byId(addresses, s.deliveryAddressId, (a) => a.id) ?? h.deliveryAddress,
      type: byId(options.types, s.typeId, (t) => t.id) ?? h.type,
      operatingUnit: byId(options.operatingUnits, s.operatingUnitId, (o) => o.id) ?? h.operatingUnit,
      customer: s.balance != null && s.creditLimit != null
          ? h.customer.withCredit(balance: s.balance!, creditLimit: s.creditLimit!)
          : h.customer,
    );

    // Lines still at the automatic price take Odoo's; a price the rep typed stays.
    final before = state;
    final prices = {...state.odooPrices, ...s.prices};
    emit(
      state.copyWith(
        header: h,
        odooPrices: prices,
        appliedPrograms: s.programIds ?? state.appliedPrograms,
        lines: [
          for (final line in state.lines) _autoLine(line, s, before),
        ],
      ),
    );

    // Programs Odoo applies that the list doesn't have yet.
    final missing = [for (final id in s.programIds ?? const <int>[]) if (!state.programs.any((p) => p.id == id)) id];
    if (missing.isNotEmpty) unawaited(_loadPrograms(h.customer, ids: missing));
  }

  /// [line] with what Odoo filled in, where the rep left it automatic: the price when it is still
  /// the automatic one (or none), commission and discounts when still 0 or Odoo's earlier value.
  OrderLineDraft _autoLine(OrderLineDraft line, OrderSuggestion s, SalesOrderFormState before) {
    var out = line;
    // Odoo's onchange price counts only when it has one (> 0) and there is no approved price.
    if (s.prices[line.product.id] case final p?
        when p > 0 &&
            state.approved[line.product.id] == null &&
            (line.unitPrice <= 0 || line.unitPrice == before.listPriceOf(line.product))) {
      out = out.copyWith(unitPrice: p);
    }
    final v = s.lineValues[line.product.id];
    final was = _odooLines[line.product.id];
    if (v != null) {
      bool auto(double current, double? earlier) => current == 0 || (earlier != null && current == earlier);
      out = out.copyWith(
        commissionPercent: v.commissionPercent != null && auto(line.commissionPercent, was?.commissionPercent)
            ? v.commissionPercent
            : null,
        commissionUnit: v.commissionUnit != null && auto(line.commissionUnit, was?.commissionUnit) ? v.commissionUnit : null,
        discAmount: v.discAmount != null && auto(line.discAmount, was?.discAmount) ? v.discAmount : null,
        finalDisc: v.finalDisc != null && auto(line.finalDisc, was?.finalDisc) ? v.finalDisc : null,
      );
      _odooLines[line.product.id] = v;
    }
    return out;
  }

  /// Odoo's prices were for the old customer or pricelist: lines still at them go back to the
  /// pricelist's price until the new answers come.
  void _clearOdooPrices() {
    final was = state.odooPrices;
    if (was.isEmpty) return;
    emit(
      state.copyWith(
        odooPrices: const {},
        lines: [
          for (final it in state.lines)
            if (was[it.product.id] case final p? when it.unitPrice == p)
              it.copyWith(unitPrice: state.header.pricelist?.priceOf(it.product.id) ?? it.unitPrice)
            else
              it,
        ],
      ),
    );
  }

  void removeLine(int productId) {
    emit(state.copyWith(lines: state.lines.where((line) => line.product.id != productId).toList()));
    _sync(['order_line']);
  }

  // --- Catalogue ------------------------------------------------------------------------------

  Future<void> loadProducts() async {
    final request = ++_productRequest;
    emit(state.copyWith(loadingProducts: true));
    final result = await _repository.getProducts(search: state.productSearch);
    if (isClosed || request != _productRequest) return;
    result.fold(
      (_) => emit(state.copyWith(loadingProducts: false)),
      (products) => emit(state.copyWith(loadingProducts: false, products: products)),
    );
  }

  void searchProducts(String text) {
    if (text.trim() == state.productSearch) return;
    emit(state.copyWith(productSearch: text.trim()));
    loadProducts();
  }

  // --- Save -----------------------------------------------------------------------------------

  /// Saves the order — for approval when [submit], else as a draft. Returns it, or null on failure
  /// (the reason is in [SalesOrderFormState.saveFailure]).
  Future<SalesOrder?> save({required bool submit}) async {
    if (state.saving) return null;
    emit(state.copyWith(saving: true, saveFailure: () => null));
    final result = await _repository.save(
      header: state.header,
      lines: state.lines,
      submit: submit,
      attachments: state.attachments,
    );
    if (isClosed) return null;
    return result.fold(
      (failure) {
        emit(state.copyWith(saving: false, saveFailure: () => failure));
        return null;
      },
      (order) {
        emit(state.copyWith(saving: false));
        // Saved (or kept on the phone for sending): the draft has done its job.
        unawaited(discardDraft());
        return order;
      },
    );
  }

  @override
  Future<void> close() {
    _draftDelay?.cancel();
    _syncDelay?.cancel();
    return super.close();
  }
}
