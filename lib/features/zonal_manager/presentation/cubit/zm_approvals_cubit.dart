import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/domain/repositories/sales_order_repository.dart';

class ZmApprovalsState extends Equatable {
  /// The orders waiting for the signed-in approver, oldest first.
  final List<SalesOrder> orders;
  final bool loading;

  /// Loaded at least once (an approver); before that the card shows nothing.
  final bool loaded;

  /// Why the last load failed; the last good list stays.
  final Failure? failure;

  const ZmApprovalsState({this.orders = const [], this.loading = false, this.loaded = false, this.failure});

  int get count => orders.length;

  @override
  List<Object?> get props => [orders, loading, loaded, failure];
}

/// What waits for the signed-in approver (a zonal or divisional manager, or a channel level): the
/// dashboard's approvals card and the side menu's badge. Loaded only for approvers.
class ZmApprovalsCubit extends Cubit<ZmApprovalsState> {
  ZmApprovalsCubit(this._repository) : super(const ZmApprovalsState());

  final SalesOrderRepository _repository;

  Future<void> load() async {
    if (state.loading) return;
    emit(ZmApprovalsState(orders: state.orders, loading: true, loaded: state.loaded));
    final result = await _repository.getApprovals();
    if (isClosed) return;
    result.fold(
      (failure) => emit(ZmApprovalsState(orders: state.orders, loaded: state.loaded, failure: failure)),
      (orders) => emit(ZmApprovalsState(orders: orders, loaded: true)),
    );
  }
}
