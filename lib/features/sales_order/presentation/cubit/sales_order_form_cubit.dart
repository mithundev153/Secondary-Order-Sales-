import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/error/failures.dart';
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
  });

  /// The sales channels that fit the order's customer (their functional units); all before one
  /// is picked.
  List<OrderOption> get channels => [for (final c in options.salesChannels) if (header.customer.fits(c)) c];

  SalesOrderTotals get totals => SalesOrderMath.totals(lines, vat: header.vat);

  List<AcceptanceCause> get causes => SalesOrderMath.causes(header, lines, total: totals.total);

  /// The pricelist's price for [product], or null when it has none.
  double? listPriceOf(Product product) => header.pricelist?.priceOf(product.id);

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
  ];
}

/// A field the order cannot be saved without.
enum SalesOrderFormMissing { customer, salesChannel, type, pricelist, vat, bond, lines, price }

/// A new sales order, the way the web's "New" opens it: the form first, the customer picked on it
/// ([setCustomer], which fills in what the customer decides), the lines, and saving it as a draft
/// or for sales approval. Given a [customer], the form starts on it.
class SalesOrderFormCubit extends Cubit<SalesOrderFormState> {
  SalesOrderFormCubit(SalesOrderRepository repository, {Customer? customer})
    : this._(repository, customer ?? Customer.none);

  SalesOrderFormCubit._(this._repository, Customer customer)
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
  int _productRequest = 0;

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

  // --- Header ---------------------------------------------------------------------------------

  void update(OrderHeader Function(OrderHeader header) change) => emit(state.copyWith(header: change(state.header)));

  /// The customers for the Customer dropdown, searched by name or code ('' for the first list).
  Future<List<Customer>> searchCustomers(String query) async {
    final result = await _repository.getCustomers(search: query);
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
    if (byId(options.pricelists, customer.pricelistId, (p) => p.id) case final pricelist?) setPricelist(pricelist);
    _refreshCredit(customer);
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

  /// A new pricelist moves the lines still at the old list price onto the new one.
  void setPricelist(Pricelist pricelist) {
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
      OrderLineDraft(product: product, packing: product.packings.firstOrNull, unitPrice: state.listPriceOf(product) ?? 0);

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
  }

  void removeLine(int productId) =>
      emit(state.copyWith(lines: state.lines.where((line) => line.product.id != productId).toList()));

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
        return order;
      },
    );
  }
}
