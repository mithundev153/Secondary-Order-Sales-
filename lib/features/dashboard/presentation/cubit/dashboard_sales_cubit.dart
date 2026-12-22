import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/domain/repositories/sales_order_repository.dart';

class DashboardSalesState extends Equatable {
  final List<SalesOrder> orders;
  final bool loading;
  final Failure? failure;

  const DashboardSalesState({this.orders = const [], this.loading = false, this.failure});

  @override
  List<Object?> get props => [orders, loading, failure];
}

class DashboardSalesCubit extends Cubit<DashboardSalesState> {
  DashboardSalesCubit(this._repository) : super(const DashboardSalesState());

  final SalesOrderRepository _repository;

  Future<void> load() async {
    if (state.loading) return;
    emit(DashboardSalesState(orders: state.orders, loading: true));

    final now = DateTime.now();
    final result = await _repository.getSalesSince(DateTime(now.year, now.month - 5));
    if (isClosed) return;

    result.fold((failure) => emit(DashboardSalesState(orders: state.orders, failure: failure)), (orders) {
      emit(DashboardSalesState(orders: orders));
    });
  }
}
