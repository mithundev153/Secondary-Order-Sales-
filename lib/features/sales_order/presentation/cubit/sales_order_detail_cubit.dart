import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/domain/repositories/sales_order_repository.dart';

class SalesOrderDetailState extends Equatable {
  final SalesOrderDetail? detail;
  final bool loading;
  final Failure? failure;

  /// A submit or cancel is on its way.
  final bool busy;

  const SalesOrderDetailState({this.detail, this.loading = false, this.failure, this.busy = false});

  @override
  List<Object?> get props => [detail, loading, failure, busy];
}

/// One order: load it, send a draft for approval, or cancel it.
class SalesOrderDetailCubit extends Cubit<SalesOrderDetailState> {
  SalesOrderDetailCubit(this._repository) : super(const SalesOrderDetailState());

  final SalesOrderRepository _repository;

  Future<void> load(int id) async {
    emit(SalesOrderDetailState(detail: state.detail, loading: true));
    final result = await _repository.getOrder(id);
    if (isClosed) return;
    result.fold(
      (failure) => emit(SalesOrderDetailState(detail: state.detail, failure: failure)),
      (detail) => emit(SalesOrderDetailState(detail: detail)),
    );
  }

  /// Returns why it failed, or null when the draft is now waiting for approval.
  Future<Failure?> submitDraft() => _act((id) => _repository.submitDraft(id));

  /// The order's PDF saved on the phone: its path, or why not.
  Future<Either<Failure, String>> downloadPdf() async {
    final order = state.detail?.order;
    if (order == null) return const Left(ServerFailure('dioNotFound'));
    return _repository.downloadOrderPdf(order.id, order.number);
  }

  /// Returns why it failed, or null when the order is now cancelled.
  Future<Failure?> cancel({String reason = ''}) => _act((id) => _repository.cancelOrder(id, reason: reason));

  Future<Failure?> _act(Future<Either<Failure, SalesOrderDetail>> Function(int id) action) async {
    final detail = state.detail;
    if (detail == null || state.busy) return null;
    emit(SalesOrderDetailState(detail: detail, busy: true));
    final result = await action(detail.order.id);
    if (isClosed) return null;
    return result.fold(
      (failure) {
        emit(SalesOrderDetailState(detail: detail));
        return failure;
      },
      (updated) {
        emit(SalesOrderDetailState(detail: updated));
        return null;
      },
    );
  }
}
