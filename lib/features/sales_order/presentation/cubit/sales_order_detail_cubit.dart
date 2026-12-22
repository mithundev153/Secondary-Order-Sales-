import 'dart:async';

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

  /// The signed-in user approves this order (it is waiting for them): Approve / Reject show.
  final bool canApprove;

  const SalesOrderDetailState({
    this.detail,
    this.loading = false,
    this.failure,
    this.busy = false,
    this.canApprove = false,
  });

  @override
  List<Object?> get props => [detail, loading, failure, busy, canApprove];
}

/// One order: load it, send a draft for approval, or cancel it.
class SalesOrderDetailCubit extends Cubit<SalesOrderDetailState> {
  SalesOrderDetailCubit(this._repository) : super(const SalesOrderDetailState());

  final SalesOrderRepository _repository;

  /// Whether the user approves the loaded order (asked once it is known to be waiting).
  bool _approver = false;

  /// Could be waiting for someone's approval: not cancelled, not a phone-only order. Whether it
  /// waits for this user, the repository works out from the channel's approval levels.
  static bool _waiting(SalesOrderDetail d) => d.order.status != SalesOrderStatus.cancelled && d.order.id > 0;

  Future<void> _checkApprover(SalesOrderDetail detail) async {
    if (!_waiting(detail)) {
      _approver = false;
      return;
    }
    _approver = (await _repository.isApproverOf(detail.order.id)).fold((_) => false, (yes) => yes);
  }

  Future<void> load(int id) async {
    emit(SalesOrderDetailState(canApprove: _approver, detail: state.detail, loading: true));
    final result = await _repository.getOrder(id);
    if (isClosed) return;
    final detail = result.fold((_) => null, (d) => d);
    if (detail == null) {
      result.fold(
        (failure) => emit(SalesOrderDetailState(canApprove: _approver, detail: state.detail, failure: failure)),
        (_) {},
      );
      return;
    }
    await _checkApprover(detail);
    if (!isClosed) emit(SalesOrderDetailState(canApprove: _approver, detail: detail));
  }

  /// The web's Discount button: returns why it failed, or null when applied.
  Future<Failure?> discount(OrderDiscountKind kind, double value) =>
      _act((id) => _repository.applyOrderDiscount(id, kind, value));

  /// The web's Final Disc. wizard on one line.
  Future<Failure?> finalDiscount(int lineId, double amount) =>
      _act((id) => _repository.setFinalDiscount(orderId: id, lineId: lineId, amount: amount));

  /// Returns why it failed, or null when the order is approved (moved on to its next step).
  Future<Failure?> approve() => _act((id) => _repository.approveOrder(id));

  /// Returns why it failed, or null when the order is rejected.
  Future<Failure?> reject({String reason = ''}) => _act((id) => _repository.rejectOrder(id, reason: reason));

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
    emit(SalesOrderDetailState(canApprove: _approver, detail: detail, busy: true));
    final result = await action(detail.order.id);
    if (isClosed) return null;
    return result.fold(
      (failure) {
        emit(SalesOrderDetailState(canApprove: _approver, detail: detail));
        return failure;
      },
      (updated) {
        // After an approve / reject: may it still (at its next level) wait for this user?
        emit(SalesOrderDetailState(canApprove: false, detail: updated));
        unawaited(
          _checkApprover(updated).then((_) {
            if (!isClosed) emit(SalesOrderDetailState(canApprove: _approver, detail: updated));
          }),
        );
        return null;
      },
    );
  }
}
