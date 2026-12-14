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
  });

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
  void setCustomer(Customer customer) {
    final h = state.header;
    final options = state.options;
    T? byId<T>(List<T> list, int id, int Function(T) idOf) => list.where((e) => idOf(e) == id).firstOrNull;

    emit(
      state.copyWith(
        header: OrderHeader(
          customer: customer,
          salesChannel: byId(options.salesChannels, customer.salesChannelId, (o) => o.id) ?? h.salesChannel,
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
  }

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
    final result = await _repository.save(header: state.header, lines: state.lines, submit: submit);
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
