import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/domain/repositories/sales_order_repository.dart';

/// Which customers the list shows.
enum CustomerFilter {
  all,

  /// No order for 30 days or more (or never).
  quiet30,

  /// No order for 60 days or more (or never).
  quiet60,

  /// Never ordered.
  never,
}

class CustomersState extends Equatable {
  final List<CustomerActivity> all;
  final bool loading;
  final Failure? failure;
  final CustomerFilter filter;
  final String search;

  const CustomersState({
    this.all = const [],
    this.loading = true,
    this.failure,
    this.filter = CustomerFilter.all,
    this.search = '',
  });

  /// The customers to show: filtered, searched; the quiet ones longest-quiet first, else by name.
  List<CustomerActivity> get shown {
    final today = DateTime.now();
    final q = search.trim().toLowerCase();
    bool keep(CustomerActivity a) {
      final days = a.daysSince(today);
      return switch (filter) {
        CustomerFilter.all => true,
        CustomerFilter.quiet30 => days == null || days >= 30,
        CustomerFilter.quiet60 => days == null || days >= 60,
        CustomerFilter.never => days == null,
      };
    }

    final list = [
      for (final a in all)
        if (keep(a) && (q.isEmpty || '${a.customer.name} ${a.customer.code} ${a.customer.phone}'.toLowerCase().contains(q))) a,
    ];
    if (filter != CustomerFilter.all) {
      // Longest without an order first; never ordered at the very top.
      list.sort((a, b) => (b.daysSince(today) ?? 1 << 30).compareTo(a.daysSince(today) ?? 1 << 30));
    }
    return list;
  }

  int count(CustomerFilter f) => CustomersState(all: all, filter: f, loading: false).shown.length;

  CustomersState copyWith({
    List<CustomerActivity>? all,
    bool? loading,
    Failure? Function()? failure,
    CustomerFilter? filter,
    String? search,
  }) => CustomersState(
    all: all ?? this.all,
    loading: loading ?? this.loading,
    failure: failure != null ? failure() : this.failure,
    filter: filter ?? this.filter,
    search: search ?? this.search,
  );

  @override
  List<Object?> get props => [all, loading, failure, filter, search];
}

/// "My customers": the user's customers with their last order, filtered to those gone quiet.
class CustomersCubit extends Cubit<CustomersState> {
  CustomersCubit(this._repository) : super(const CustomersState());

  final SalesOrderRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(loading: true, failure: () => null));
    final result = await _repository.getMyCustomers();
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(loading: false, failure: () => failure)),
      (list) => emit(state.copyWith(loading: false, all: list)),
    );
  }

  void filter(CustomerFilter filter) => emit(state.copyWith(filter: filter));

  void search(String text) => emit(state.copyWith(search: text));
}

class CustomerProfileState extends Equatable {
  final Customer customer;
  final bool loadingCredit;
  final List<SalesOrder> orders;
  final bool loadingOrders;
  final Failure? ordersFailure;

  const CustomerProfileState({
    required this.customer,
    this.loadingCredit = true,
    this.orders = const [],
    this.loadingOrders = true,
    this.ordersFailure,
  });

  CustomerProfileState copyWith({
    Customer? customer,
    bool? loadingCredit,
    List<SalesOrder>? orders,
    bool? loadingOrders,
    Failure? Function()? ordersFailure,
  }) => CustomerProfileState(
    customer: customer ?? this.customer,
    loadingCredit: loadingCredit ?? this.loadingCredit,
    orders: orders ?? this.orders,
    loadingOrders: loadingOrders ?? this.loadingOrders,
    ordersFailure: ordersFailure != null ? ordersFailure() : this.ordersFailure,
  );

  @override
  List<Object?> get props => [customer, loadingCredit, orders, loadingOrders, ordersFailure];
}

/// One customer: the server's balance and credit limit now, and their latest orders.
class CustomerProfileCubit extends Cubit<CustomerProfileState> {
  CustomerProfileCubit(this._repository, Customer customer) : super(CustomerProfileState(customer: customer));

  final SalesOrderRepository _repository;

  SalesOrderRepository get repository => _repository;

  Future<void> load() async {
    emit(state.copyWith(loadingCredit: true, loadingOrders: true, ordersFailure: () => null));
    await Future.wait([_credit(), _orders()]);
  }

  Future<void> _credit() async {
    final result = await _repository.refreshCredit(state.customer);
    if (isClosed) return;
    emit(state.copyWith(loadingCredit: false, customer: result.fold((_) => null, (c) => c)));
  }

  Future<void> _orders() async {
    final result = await _repository.getCustomerOrders(state.customer.id);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(loadingOrders: false, ordersFailure: () => failure)),
      (orders) => emit(state.copyWith(loadingOrders: false, orders: orders)),
    );
  }
}
