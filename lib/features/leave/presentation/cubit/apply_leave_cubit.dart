import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/core/offline/offline.dart';
import 'package:secondary_sales/features/leave/domain/entities/leave_application.dart';
import 'package:secondary_sales/features/leave/domain/entities/leave_type.dart';
import 'package:secondary_sales/features/leave/domain/usecases/leave_usecases.dart';

enum ApplyLeaveStatus { editing, submitting, sent, queued, failed }

class ApplyLeaveState extends Equatable {
  final List<LeaveType> types;
  final bool typesLoading;

  /// Why the types didn't load; the form then asks for the type's id instead.
  final Failure? typesFailure;

  final ApplyLeaveStatus status;

  /// Why the last submit failed (the server's own words, e.g. not enough balance).
  final Failure? failure;

  const ApplyLeaveState({
    this.types = const [],
    this.typesLoading = false,
    this.typesFailure,
    this.status = ApplyLeaveStatus.editing,
    this.failure,
  });

  ApplyLeaveState copyWith({
    List<LeaveType>? types,
    bool? typesLoading,
    Failure? typesFailure,
    bool clearTypesFailure = false,
    ApplyLeaveStatus? status,
    Failure? failure,
  }) => ApplyLeaveState(
    types: types ?? this.types,
    typesLoading: typesLoading ?? this.typesLoading,
    typesFailure: clearTypesFailure ? null : (typesFailure ?? this.typesFailure),
    status: status ?? this.status,
    failure: failure,
  );

  @override
  List<Object?> get props => [types, typesLoading, typesFailure, status, failure];
}

class ApplyLeaveCubit extends Cubit<ApplyLeaveState> {
  ApplyLeaveCubit({required GetLeaveTypesUseCase getLeaveTypes, required ApplyLeaveUseCase applyLeave})
    : _getLeaveTypes = getLeaveTypes,
      _applyLeave = applyLeave,
      super(const ApplyLeaveState());

  final GetLeaveTypesUseCase _getLeaveTypes;
  final ApplyLeaveUseCase _applyLeave;

  Future<void> loadTypes() async {
    emit(state.copyWith(typesLoading: true, clearTypesFailure: true));
    final result = await _getLeaveTypes();
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(typesLoading: false, typesFailure: failure)),
      (types) => emit(state.copyWith(typesLoading: false, types: types)),
    );
  }

  Future<void> submit(LeaveApplication application) async {
    if (state.status == ApplyLeaveStatus.submitting) return;
    emit(state.copyWith(status: ApplyLeaveStatus.submitting));

    final result = await _applyLeave(application);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(status: ApplyLeaveStatus.failed, failure: failure)),
      (outcome) => emit(
        state.copyWith(status: outcome == SubmitOutcome.sent ? ApplyLeaveStatus.sent : ApplyLeaveStatus.queued),
      ),
    );
  }
}
