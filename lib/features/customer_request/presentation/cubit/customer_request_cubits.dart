import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/customer_request/domain/entities/customer_request.dart';
import 'package:gbserp/features/customer_request/domain/repositories/customer_request_repository.dart';

// --- The form ---------------------------------------------------------------------------------

class CustomerRequestFormState extends Equatable {
  final CustomerRequestOptions options;
  final bool loading;
  final bool sending;
  final Failure? failure;

  /// Set once sent: online, or kept on the phone.
  final CustomerRequestSent? sent;

  const CustomerRequestFormState({
    this.options = const CustomerRequestOptions(),
    this.loading = true,
    this.sending = false,
    this.failure,
    this.sent,
  });

  CustomerRequestFormState copyWith({
    CustomerRequestOptions? options,
    bool? loading,
    bool? sending,
    Failure? Function()? failure,
    CustomerRequestSent? sent,
  }) => CustomerRequestFormState(
    options: options ?? this.options,
    loading: loading ?? this.loading,
    sending: sending ?? this.sending,
    failure: failure != null ? failure() : this.failure,
    sent: sent ?? this.sent,
  );

  @override
  List<Object?> get props => [options, loading, sending, failure, sent];
}

/// The "New customer" form: loads its choices, checks for a customer already in Odoo, sends.
class CustomerRequestFormCubit extends Cubit<CustomerRequestFormState> {
  CustomerRequestFormCubit(this._repository) : super(const CustomerRequestFormState());

  final CustomerRequestRepository _repository;

  Future<void> start() async {
    final result = await _repository.getOptions();
    if (isClosed) return;
    // Without choices (offline, first time) the form still works: those fields are left out.
    emit(state.copyWith(loading: false, options: result.fold((_) => null, (o) => o)));
  }

  Future<List<SimilarCustomer>> similar(CustomerRequest request) async =>
      (await _repository.findSimilar(name: request.name, mobile: request.mobile)).fold((_) => const [], (list) => list);

  Future<void> send(CustomerRequest request) async {
    emit(state.copyWith(sending: true, failure: () => null));
    final result = await _repository.send(request);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(sending: false, failure: () => failure)),
      (sent) => emit(state.copyWith(sending: false, sent: sent)),
    );
  }
}

// --- My requests ------------------------------------------------------------------------------

class CustomerRequestsState extends Equatable {
  final List<RequestedCustomer> requests;
  final bool loading;
  final Failure? failure;

  const CustomerRequestsState({this.requests = const [], this.loading = true, this.failure});

  @override
  List<Object?> get props => [requests, loading, failure];
}

/// The user's requests; reloads when one waiting on the phone is sent.
class CustomerRequestsCubit extends Cubit<CustomerRequestsState> {
  CustomerRequestsCubit(this._repository, {Stream<int>? pendingOnPhone}) : super(const CustomerRequestsState()) {
    _pending = pendingOnPhone?.distinct().skip(1).listen((_) => load());
  }

  final CustomerRequestRepository _repository;
  StreamSubscription<int>? _pending;

  Future<void> load() async {
    emit(CustomerRequestsState(requests: state.requests, loading: true));
    final result = await _repository.myRequests();
    if (isClosed) return;
    result.fold(
      (failure) => emit(CustomerRequestsState(requests: state.requests, loading: false, failure: failure)),
      (list) => emit(CustomerRequestsState(requests: list, loading: false)),
    );
  }

  @override
  Future<void> close() {
    _pending?.cancel();
    return super.close();
  }
}
