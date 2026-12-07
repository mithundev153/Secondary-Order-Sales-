import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:secondary_sales/features/secondary_order/domain/repositories/secondary_order_repository.dart';

class SecondaryOrdersState extends Equatable {
  /// The filter keys, as the common filter sheet (`ListFilterSheet`) reads and writes them. The
  /// API's list will take the same names.
  static const String statusKey = 'status';
  static const String fromKey = 'from_date';
  static const String toKey = 'to_date';

  final List<SecondaryOrder> orders;
  final bool loading;
  final Failure? failure;

  /// Null: every status.
  final SecondaryOrderStatus? status;

  /// Orders placed on or after [from] and on or before [to] (whole days); null: no bound.
  final DateTime? from;
  final DateTime? to;

  /// Matched against the order number, the outlet's name and code.
  final String search;

  const SecondaryOrdersState({
    this.orders = const [],
    this.loading = false,
    this.failure,
    this.status,
    this.from,
    this.to,
    this.search = '',
  });

  List<SecondaryOrder> get shown {
    final query = search.trim().toLowerCase();
    final end = to == null ? null : DateTime(to!.year, to!.month, to!.day + 1);
    return [
      for (final order in orders)
        if ((status == null || order.status == status) &&
            (from == null || !order.date.isBefore(from!)) &&
            (end == null || order.date.isBefore(end)) &&
            (query.isEmpty ||
                order.number.toLowerCase().contains(query) ||
                order.outlet.name.toLowerCase().contains(query) ||
                order.outlet.code.toLowerCase().contains(query)))
          order,
    ];
  }

  int count(SecondaryOrderStatus status) => orders.where((o) => o.status == status).length;

  /// The filters in force, by key, for the filter sheet and its chips.
  Map<String, String> get filterValues => {
    if (status case final s?) statusKey: s.name,
    if (from case final f?) fromKey: _apiDate(f),
    if (to case final t?) toKey: _apiDate(t),
  };

  bool get hasFilters => status != null || from != null || to != null;

  static String _apiDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  SecondaryOrdersState copyWith({
    List<SecondaryOrder>? orders,
    bool? loading,
    Failure? Function()? failure,
    SecondaryOrderStatus? Function()? status,
    DateTime? Function()? from,
    DateTime? Function()? to,
    String? search,
  }) => SecondaryOrdersState(
    orders: orders ?? this.orders,
    loading: loading ?? this.loading,
    failure: failure != null ? failure() : this.failure,
    status: status != null ? status() : this.status,
    from: from != null ? from() : this.from,
    to: to != null ? to() : this.to,
    search: search ?? this.search,
  );

  @override
  List<Object?> get props => [orders, loading, failure, status, from, to, search];
}

/// My secondary orders, with the filters (status, date range) and the search. Shared by the main
/// screen's tabs.
class SecondaryOrdersCubit extends Cubit<SecondaryOrdersState> {
  SecondaryOrdersCubit(this._repository) : super(const SecondaryOrdersState());

  final SecondaryOrderRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(loading: true, failure: () => null));
    final result = await _repository.getOrders();
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(loading: false, failure: () => failure)),
      (orders) => emit(state.copyWith(loading: false, orders: orders)),
    );
  }

  /// Null: every status. The date range stays.
  void filter(SecondaryOrderStatus? status) => emit(state.copyWith(status: () => status));

  /// What the filter sheet returned, by key; a key left out clears that filter.
  void applyFilters(Map<String, String> values) {
    final statusName = values[SecondaryOrdersState.statusKey];
    emit(
      state.copyWith(
        status: () => SecondaryOrderStatus.values.where((s) => s.name == statusName).firstOrNull,
        from: () => DateTime.tryParse(values[SecondaryOrdersState.fromKey] ?? ''),
        to: () => DateTime.tryParse(values[SecondaryOrdersState.toKey] ?? ''),
      ),
    );
  }

  void searchFor(String text) => emit(state.copyWith(search: text));
}
