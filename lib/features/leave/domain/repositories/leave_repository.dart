import 'package:dartz/dartz.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/core/offline/offline.dart';
import 'package:secondary_sales/features/leave/domain/entities/leave_application.dart';
import 'package:secondary_sales/features/leave/domain/entities/leave_request.dart';
import 'package:secondary_sales/features/leave/domain/entities/leave_type.dart';

abstract class LeaveRepository {
  /// Saved on the phone for a day, so the form opens offline.
  Future<Either<Failure, List<LeaveType>>> getLeaveTypes();

  /// The server's list; offline, the one saved last time (with when).
  Future<Either<Failure, Cached<LeaveRequests>>> getLeaveRequests({int? year});

  /// Online: sent now, and a refusal comes straight back. Offline: kept in the outbox and sent
  /// by itself later.
  Future<Either<Failure, SubmitOutcome>> apply(LeaveApplication application);

  /// Applications still on the phone (waiting, or turned down by the server).
  Stream<List<QueuedLeave>> watchQueued();
}
