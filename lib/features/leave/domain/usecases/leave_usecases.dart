import 'package:dartz/dartz.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/core/offline/offline.dart';
import 'package:secondary_sales/features/leave/domain/entities/leave_application.dart';
import 'package:secondary_sales/features/leave/domain/entities/leave_request.dart';
import 'package:secondary_sales/features/leave/domain/entities/leave_type.dart';
import 'package:secondary_sales/features/leave/domain/repositories/leave_repository.dart';

class GetLeaveTypesUseCase {
  GetLeaveTypesUseCase(this.repository);
  final LeaveRepository repository;

  Future<Either<Failure, List<LeaveType>>> call() => repository.getLeaveTypes();
}

class GetLeaveRequestsUseCase {
  GetLeaveRequestsUseCase(this.repository);
  final LeaveRepository repository;

  Future<Either<Failure, Cached<LeaveRequests>>> call({int? year}) => repository.getLeaveRequests(year: year);
}

class ApplyLeaveUseCase {
  ApplyLeaveUseCase(this.repository);
  final LeaveRepository repository;

  Future<Either<Failure, SubmitOutcome>> call(LeaveApplication application) {
    if (application.toDate.isBefore(application.fromDate)) {
      return Future.value(const Left(ValidationFailure('leaveDatesInvalid')));
    }
    if (application.reason.trim().isEmpty) return Future.value(const Left(ValidationFailure('leaveReasonRequired')));
    return repository.apply(application);
  }
}

class WatchQueuedLeavesUseCase {
  WatchQueuedLeavesUseCase(this.repository);
  final LeaveRepository repository;

  Stream<List<QueuedLeave>> call() => repository.watchQueued();
}
