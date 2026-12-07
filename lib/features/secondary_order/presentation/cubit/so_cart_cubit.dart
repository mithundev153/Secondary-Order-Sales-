import 'dart:async';
import 'dart:collection';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:primary_order/core/error/failures.dart';
import 'package:primary_order/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:primary_order/features/secondary_order/domain/pricing/so_pricing.dart';
import 'package:primary_order/features/secondary_order/domain/repositories/secondary_order_repository.dart';

class SoCartState extends Equatable {
  final Outlet outlet;
  final List<SoCategory> categories;

  /// Null: every category.
  final int? categoryId;
  final String search;
  final List<SoProduct> products;
  final bool loading;
  final Failure? failure;

  /// The cart, in the order products were added (product id → line).
  final Map<int, SoLine> cart;

  /// The pack picked on a product's card before it is in the cart.
  final Map<int, SoPack> packs;
  final List<InvoiceOffer> invoiceOffers;
  final PaymentType payment;
  final DateTime deliveryDate;
  final String note;
  final bool submitting;
  final Failure? submitFailure;

  SoCartState({
    required this.outlet,
    this.categories = const [],
    this.categoryId,
    this.search = '',
    this.products = const [],
    this.loading = false,
    this.failure,
    this.cart = const {},
    this.packs = const {},
    this.invoiceOffers = const [],
    this.payment = PaymentType.cash,
    DateTime? deliveryDate,
    this.note = '',
    this.submitting = false,
    this.submitFailure,
  }) : deliveryDate = deliveryDate ?? _tomorrow();

  static DateTime _tomorrow() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1);
  }

  List<SoLine> get lines => cart.values.toList();

  int get lineCount => cart.length;

  double get totalQty => cart.values.fold(0.0, (sum, line) => sum + line.qty);

  /// Offers and totals, worked out from the cart.
  SoPricing get pricing => SoPricingCalculator.price(lines, invoiceOffers: invoiceOffers);

  /// Lines asking for more than the stock holds.
  List<SoLine> get overStock => cart.values.where((l) => l.overStock).toList();

  SoPack packOf(SoProduct product) => cart[product.id]?.pack ?? packs[product.id] ?? product.basePack;

  double qtyOf(SoProduct product) => cart[product.id]?.qty ?? 0;

  SoCartState copyWith({
    List<SoCategory>? categories,
    int? Function()? categoryId,
    String? search,
    List<SoProduct>? products,
    bool? loading,
    Failure? Function()? failure,
    Map<int, SoLine>? cart,
    Map<int, SoPack>? packs,
    List<InvoiceOffer>? invoiceOffers,
    PaymentType? payment,
    DateTime? deliveryDate,
    String? note,
    bool? submitting,
    Failure? Function()? submitFailure,
  }) => SoCartState(
    outlet: outlet,
    categories: categories ?? this.categories,
    categoryId: categoryId != null ? categoryId() : this.categoryId,
    search: search ?? this.search,
    products: products ?? this.products,
    loading: loading ?? this.loading,
    failure: failure != null ? failure() : this.failure,
    cart: cart ?? this.cart,
    packs: packs ?? this.packs,
    invoiceOffers: invoiceOffers ?? this.invoiceOffers,
    payment: payment ?? this.payment,
    deliveryDate: deliveryDate ?? this.deliveryDate,
    note: note ?? this.note,
    submitting: submitting ?? this.submitting,
    submitFailure: submitFailure != null ? submitFailure() : this.submitFailure,
  );

  @override
  List<Object?> get props => [
    outlet,
    categories,
    categoryId,
    search,
    products,
    loading,
    failure,
    cart,
    packs,
    invoiceOffers,
    payment,
    deliveryDate,
    note,
    submitting,
    submitFailure,
  ];
}

/// A new secondary order for one outlet: the catalogue (by category, by search) and the cart,
/// from picking to submitting. One instance is shared by the products and review pages.
class SoCartCubit extends Cubit<SoCartState> {
  SoCartCubit(this._repository, {required Outlet outlet}) : super(SoCartState(outlet: outlet));

  final SecondaryOrderRepository _repository;

  /// Bumped by each product load, so an older answer that lands late is dropped.
  int _request = 0;

  Future<void> start() async {
    final (categories, offers) = await (_repository.getCategories(), _repository.getInvoiceOffers()).wait;
    if (isClosed) return;
    categories.fold(
      (failure) => emit(state.copyWith(failure: () => failure)),
      (list) => emit(state.copyWith(categories: list)),
    );
    offers.fold((_) {}, (list) => emit(state.copyWith(invoiceOffers: list)));
    await loadProducts();
  }

  Future<void> loadProducts() async {
    final request = ++_request;
    emit(state.copyWith(loading: true, failure: () => null));
    final result = await _repository.getProducts(categoryId: state.categoryId, search: state.search);
    if (isClosed || request != _request) return;
    result.fold(
      (failure) => emit(state.copyWith(loading: false, failure: () => failure)),
      (products) => emit(state.copyWith(loading: false, products: products)),
    );
  }

  void selectCategory(int? id) {
    if (id == state.categoryId) return;
    emit(state.copyWith(categoryId: () => id));
    loadProducts();
  }

  void searchFor(String text) {
    if (text.trim() == state.search) return;
    emit(state.copyWith(search: text.trim()));
    loadProducts();
  }

  void setPack(SoProduct product, SoPack pack) {
    final line = state.cart[product.id];
    if (line != null) {
      emit(state.copyWith(cart: _with(product.id, line.copyWith(pack: pack))));
    } else {
      emit(state.copyWith(packs: {...state.packs, product.id: pack}));
    }
  }

  /// 0 takes the product out of the cart.
  void setQty(SoProduct product, double qty) {
    if (qty <= 0) return remove(product.id);
    final line = state.cart[product.id];
    emit(
      state.copyWith(
        cart: _with(product.id, line?.copyWith(qty: qty) ?? SoLine(product: product, pack: state.packOf(product), qty: qty)),
        submitFailure: () => null,
      ),
    );
  }

  void remove(int productId) {
    if (!state.cart.containsKey(productId)) return;
    emit(state.copyWith(cart: LinkedHashMap<int, SoLine>.of(state.cart)..remove(productId)));
  }

  void setPayment(PaymentType payment) => emit(state.copyWith(payment: payment));

  void setDeliveryDate(DateTime date) => emit(state.copyWith(deliveryDate: date));

  void setNote(String note) => emit(state.copyWith(note: note));

  /// Returns the order, or null when it failed ([SoCartState.submitFailure]).
  Future<SecondaryOrder?> submit() async {
    if (state.submitting || state.cart.isEmpty) return null;
    emit(state.copyWith(submitting: true, submitFailure: () => null));
    final result = await _repository.submit(
      outlet: state.outlet,
      lines: state.lines,
      payment: state.payment,
      deliveryDate: state.deliveryDate,
      note: state.note.trim(),
    );
    if (isClosed) return null;
    return result.fold(
      (failure) {
        emit(state.copyWith(submitting: false, submitFailure: () => failure));
        return null;
      },
      (order) {
        emit(state.copyWith(submitting: false, cart: const {}, packs: const {}, note: ''));
        return order;
      },
    );
  }

  Map<int, SoLine> _with(int id, SoLine line) => LinkedHashMap<int, SoLine>.of(state.cart)..[id] = line;
}
