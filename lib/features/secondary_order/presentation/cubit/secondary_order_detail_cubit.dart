import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:secondary_sales/features/secondary_order/domain/repositories/secondary_order_repository.dart';

class SecondaryOrderDetailState extends Equatable {
  final SecondaryOrderDetail? detail;
  final bool loading;
  final Failure? failure;
  final bool cancelling;

  const SecondaryOrderDetailState({this.detail, this.loading = false, this.failure, this.cancelling = false});

  @override
  List<Object?> get props => [detail, loading, failure, cancelling];
}

class SecondaryOrderDetailCubit extends Cubit<SecondaryOrderDetailState> {
  SecondaryOrderDetailCubit(this._repository) : super(const SecondaryOrderDetailState());

  final SecondaryOrderRepository _repository;

  Future<void> load(int id) async {
    emit(SecondaryOrderDetailState(detail: state.detail, loading: true));
    final result = await _repository.getOrder(id);
    if (isClosed) return;
    result.fold(
      (failure) => emit(SecondaryOrderDetailState(detail: state.detail, failure: failure)),
      (detail) => emit(SecondaryOrderDetailState(detail: detail)),
    );
  }

  /// Returns why it failed, or null when the order is now cancelled.
  Future<Failure?> cancel({String reason = ''}) async {
    final detail = state.detail;
    if (detail == null || state.cancelling) return null;
    emit(SecondaryOrderDetailState(detail: detail, cancelling: true));
    final result = await _repository.cancelOrder(detail.order.id, reason: reason);
    if (isClosed) return null;
    return result.fold(
      (failure) {
        emit(SecondaryOrderDetailState(detail: detail));
        return failure;
      },
      (cancelled) {
        emit(SecondaryOrderDetailState(detail: cancelled));
        return null;
      },
    );
  }
}
