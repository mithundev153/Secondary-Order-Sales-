import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/domain/repositories/sales_order_repository.dart';

class CustomersState extends Equatable {
  final List<Customer> customers;
  final String search;
  final bool loading;
  final Failure? failure;

  const CustomersState({this.customers = const [], this.search = '', this.loading = false, this.failure});

  @override
  List<Object?> get props => [customers, search, loading, failure];
}

/// The customers to pick from for a new sales order.
class CustomersCubit extends Cubit<CustomersState> {
  CustomersCubit(this._repository) : super(const CustomersState());

  final SalesOrderRepository _repository;
  int _request = 0;

  Future<void> load() async {
    final request = ++_request;
    emit(CustomersState(customers: state.customers, search: state.search, loading: true));
    final result = await _repository.getCustomers(search: state.search);
    if (isClosed || request != _request) return;
    result.fold(
      (failure) => emit(CustomersState(customers: state.customers, search: state.search, failure: failure)),
      (customers) => emit(CustomersState(customers: customers, search: state.search)),
    );
  }

  void searchFor(String text) {
    if (text.trim() == state.search) return;
    emit(CustomersState(customers: state.customers, search: text.trim(), loading: state.loading));
    load();
  }
}
