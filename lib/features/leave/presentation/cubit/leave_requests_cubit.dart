import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/core/offline/offline.dart';
import 'package:secondary_sales/features/leave/domain/entities/leave_request.dart';
import 'package:secondary_sales/features/leave/domain/usecases/leave_usecases.dart';

class LeaveRequestsState extends Equatable {
  /// The server's list (or the copy saved on the phone), with when it was saved.
  final Cached<LeaveRequests>? requests;

  /// Applications still on the phone.
  final List<QueuedLeave> queued;
  final bool loading;
  final Failure? failure;

  const LeaveRequestsState({this.requests, this.queued = const [], this.loading = false, this.failure});

  LeaveRequestsState copyWith({
    Cached<LeaveRequests>? requests,
    List<QueuedLeave>? queued,
    bool? loading,
    Failure? failure,
    bool clearFailure = false,
  }) => LeaveRequestsState(
    requests: requests ?? this.requests,
    queued: queued ?? this.queued,
    loading: loading ?? this.loading,
    failure: clearFailure ? null : (failure ?? this.failure),
  );

  @override
  List<Object?> get props => [requests?.data, requests?.savedAt, requests?.fromCache, queued, loading, failure];
}

class LeaveRequestsCubit extends Cubit<LeaveRequestsState> {
  LeaveRequestsCubit({required GetLeaveRequestsUseCase getLeaveRequests, required WatchQueuedLeavesUseCase watchQueued})
    : _getLeaveRequests = getLeaveRequests,
      super(const LeaveRequestsState()) {
    _queuedSub = watchQueued().listen((queued) {
      final before = state.queued.length;
      if (!isClosed) emit(state.copyWith(queued: queued));
      // One just reached the server: the list now has it.
      if (queued.length < before) unawaited(load());
    });
  }

  final GetLeaveRequestsUseCase _getLeaveRequests;
  late final StreamSubscription<List<QueuedLeave>> _queuedSub;

  /// Returns why it failed, when it did.
  Future<Failure?> load() async {
    if (state.loading) return null;
    emit(state.copyWith(loading: true, clearFailure: true));
    final result = await _getLeaveRequests();
    if (isClosed) return null;
    return result.fold(
      (failure) {
        emit(state.copyWith(loading: false, failure: failure));
        return failure;
      },
      (requests) {
        emit(state.copyWith(loading: false, requests: requests));
        return null;
      },
    );
  }

  @override
  Future<void> close() async {
    await _queuedSub.cancel();
    return super.close();
  }
}
