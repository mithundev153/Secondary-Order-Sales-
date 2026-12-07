import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:secondary_sales/features/secondary_order/domain/repositories/secondary_order_repository.dart';

class OutletsState extends Equatable {
  final List<Outlet> outlets;
  final String search;
  final bool loading;
  final Failure? failure;

  const OutletsState({this.outlets = const [], this.search = '', this.loading = false, this.failure});

  @override
  List<Object?> get props => [outlets, search, loading, failure];
}

/// The outlets to pick from for a new order.
class OutletsCubit extends Cubit<OutletsState> {
  OutletsCubit(this._repository) : super(const OutletsState());

  final SecondaryOrderRepository _repository;
  int _request = 0;

  Future<void> load() async {
    final request = ++_request;
    emit(OutletsState(outlets: state.outlets, search: state.search, loading: true));
    final result = await _repository.getOutlets(search: state.search);
    if (isClosed || request != _request) return;
    result.fold(
      (failure) => emit(OutletsState(outlets: state.outlets, search: state.search, failure: failure)),
      (outlets) => emit(OutletsState(outlets: outlets, search: state.search)),
    );
  }

  void searchFor(String text) {
    if (text.trim() == state.search) return;
    emit(OutletsState(outlets: state.outlets, search: text.trim(), loading: state.loading));
    load();
  }
}
