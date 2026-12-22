import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/domain/repositories/sales_order_repository.dart';

class SalesOrdersState extends Equatable {
  /// The filter keys, as the common filter sheet (`ListFilterSheet`) reads and writes them. The
  /// API's list will take the same names.
  static const String statusKey = 'status';
  static const String fromKey = 'from_date';
  static const String toKey = 'to_date';

  /// The pages loaded so far; the server has already filtered and searched them.
  final List<SalesOrder> orders;

  /// How many orders match on the server, all pages together.
  final int total;
  final bool loading;
  final bool loadingMore;

  /// Why the first page failed (shown when there is nothing to show).
  final Failure? failure;

  /// Why the next page failed (a retry under the list).
  final Failure? loadMoreFailure;

  /// Null: every status.
  final SalesOrderStatus? status;

  /// Orders placed on or after [from] and on or before [to] (whole days); null: no bound.
  final DateTime? from;
  final DateTime? to;

  /// Matched against the order number, the customer's name and code.
  final String search;

  const SalesOrdersState({
    this.orders = const [],
    this.total = 0,
    this.loading = false,
    this.loadingMore = false,
    this.failure,
    this.loadMoreFailure,
    this.status,
    this.from,
    this.to,
    this.search = '',
  });

  /// What the list shows: the server's answer as it is.
  List<SalesOrder> get shown => orders;

  bool get hasMore => orders.length < total;

  SalesOrderQuery get query => SalesOrderQuery(status: status, from: from, to: to, search: search.trim());

  /// The filters in force, by key, for the filter sheet and its chips.
  Map<String, String> get filterValues => {
    if (status case final s?) statusKey: s.name,
    if (from case final f?) fromKey: _apiDate(f),
    if (to case final t?) toKey: _apiDate(t),
  };

  bool get hasFilters => status != null || from != null || to != null;

  static String _apiDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  SalesOrdersState copyWith({
    List<SalesOrder>? orders,
    int? total,
    bool? loading,
    bool? loadingMore,
    Failure? Function()? failure,
    Failure? Function()? loadMoreFailure,
    SalesOrderStatus? Function()? status,
    DateTime? Function()? from,
    DateTime? Function()? to,
    String? search,
  }) => SalesOrdersState(
    orders: orders ?? this.orders,
    total: total ?? this.total,
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    failure: failure != null ? failure() : this.failure,
    loadMoreFailure: loadMoreFailure != null ? loadMoreFailure() : this.loadMoreFailure,
    status: status != null ? status() : this.status,
    from: from != null ? from() : this.from,
    to: to != null ? to() : this.to,
    search: search ?? this.search,
  );

  @override
  List<Object?> get props => [orders, total, loading, loadingMore, failure, loadMoreFailure, status, from, to, search];
}

/// My sales orders from the server, a page at a time, with the filters (status, date range) and the
/// search — all applied by the server. Shared by the main screen's tabs.
///
/// [pendingOrders] counts the orders waiting on the phone: when one is kept offline, or the sync
/// engine sends one, the list reloads by itself.
class SalesOrdersCubit extends Cubit<SalesOrdersState> {
  SalesOrdersCubit(this._repository, {Stream<int>? pendingOrders, this.salespersonId}) : super(const SalesOrdersState()) {
    _pendingSub = pendingOrders?.distinct().skip(1).listen((_) => load());
  }

  final SalesOrderRepository _repository;

  /// Only this salesperson's orders (a manager's view of one of their team).
  final int? salespersonId;

  SalesOrderQuery get _query {
    final q = state.query;
    return SalesOrderQuery(status: q.status, from: q.from, to: q.to, search: q.search, salespersonId: salespersonId);
  }

  Timer? _searchDelay;
  StreamSubscription<int>? _pendingSub;

  /// Bumped by every new first-page load, so an older answer arriving late is dropped.
  int _request = 0;

  /// The first page again, with the filters in force: first load, pull to refresh, a filter or
  /// search changed, an order saved.
  Future<void> load() async {
    final request = ++_request;
    emit(state.copyWith(loading: true, loadingMore: false, failure: () => null, loadMoreFailure: () => null));
    final result = await _repository.getOrders(query: _query);
    if (isClosed || request != _request) return;
    result.fold(
      (failure) => emit(state.copyWith(loading: false, failure: () => failure)),
      (page) => emit(state.copyWith(loading: false, orders: page.orders, total: page.total)),
    );
  }

  /// The next page, when the end of the list comes into view.
  Future<void> loadMore() async {
    if (state.loading || state.loadingMore || !state.hasMore) return;
    final request = _request;
    emit(state.copyWith(loadingMore: true, loadMoreFailure: () => null));
    final result = await _repository.getOrders(query: _query, offset: state.orders.length);
    if (isClosed || request != _request) return;
    result.fold(
      (failure) => emit(state.copyWith(loadingMore: false, loadMoreFailure: () => failure)),
      (page) => emit(
        state.copyWith(loadingMore: false, orders: [...state.orders, ...page.orders], total: page.total),
      ),
    );
  }

  /// Null: every status. The date range stays.
  void filter(SalesOrderStatus? status) {
    emit(state.copyWith(status: () => status));
    load();
  }

  /// What the filter sheet returned, by key; a key left out clears that filter.
  void applyFilters(Map<String, String> values) {
    final statusName = values[SalesOrdersState.statusKey];
    emit(
      state.copyWith(
        status: () => SalesOrderStatus.values.where((s) => s.name == statusName).firstOrNull,
        from: () => DateTime.tryParse(values[SalesOrdersState.fromKey] ?? ''),
        to: () => DateTime.tryParse(values[SalesOrdersState.toKey] ?? ''),
      ),
    );
    load();
  }

  /// Asks the server once typing pauses.
  void searchFor(String text) {
    if (text == state.search) return;
    emit(state.copyWith(search: text));
    _searchDelay?.cancel();
    _searchDelay = Timer(const Duration(milliseconds: 400), load);
  }

  @override
  Future<void> close() {
    _searchDelay?.cancel();
    _pendingSub?.cancel();
    return super.close();
  }
}
