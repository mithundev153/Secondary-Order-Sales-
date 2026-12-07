import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:primary_order/core/error/failures.dart';
import 'package:primary_order/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:primary_order/features/secondary_order/domain/repositories/secondary_order_repository.dart';

class SecondaryOrdersState extends Equatable {
  final List<SecondaryOrder> orders;
  final bool loading;
  final Failure? failure;

  /// Null: every status.
  final SecondaryOrderStatus? status;

  /// Matched against the order number, the outlet's name and code.
  final String search;

  const SecondaryOrdersState({
    this.orders = const [],
    this.loading = false,
    this.failure,
    this.status,
    this.search = '',
  });

  List<SecondaryOrder> get shown {
    final query = search.trim().toLowerCase();
    return [
      for (final order in orders)
        if ((status == null || order.status == status) &&
            (query.isEmpty ||
                order.number.toLowerCase().contains(query) ||
                order.outlet.name.toLowerCase().contains(query) ||
                order.outlet.code.toLowerCase().contains(query)))
          order,
    ];
  }

  int count(SecondaryOrderStatus status) => orders.where((o) => o.status == status).length;

  SecondaryOrdersState copyWith({
    List<SecondaryOrder>? orders,
    bool? loading,
    Failure? Function()? failure,
    SecondaryOrderStatus? Function()? status,
    String? search,
  }) => SecondaryOrdersState(
    orders: orders ?? this.orders,
    loading: loading ?? this.loading,
    failure: failure != null ? failure() : this.failure,
    status: status != null ? status() : this.status,
    search: search ?? this.search,
  );

  @override
  List<Object?> get props => [orders, loading, failure, status, search];
}

/// My secondary orders, with the status filter and the search. Shared by the main screen's tabs.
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

  /// Null: every status.
  void filter(SecondaryOrderStatus? status) => emit(state.copyWith(status: () => status));

  void searchFor(String text) => emit(state.copyWith(search: text));
}
