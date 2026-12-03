import 'package:equatable/equatable.dart';

/// A leave request as the server has it (`GET /api/v1/leave/requests`).
class LeaveRequest extends Equatable {
  final int id;
  final String leaveRef;
  final String leaveType;
  final DateTime? fromDate;
  final DateTime? toDate;
  final num numberOfDays;

  /// `pending_approval`, `approved`, `rejected`, `cancelled`.
  final String status;
  final DateTime? submittedDate;
  final String approver;
  final bool canCancel;

  const LeaveRequest({
    required this.id,
    required this.leaveRef,
    required this.leaveType,
    required this.fromDate,
    required this.toDate,
    required this.numberOfDays,
    required this.status,
    required this.submittedDate,
    required this.approver,
    required this.canCancel,
  });

  @override
  List<Object?> get props => [id, leaveRef, leaveType, fromDate, toDate, numberOfDays, status, submittedDate, approver];
}

/// The list with its status counts (`meta`).
class LeaveRequests extends Equatable {
  final List<LeaveRequest> items;
  final int total;
  final int pending;
  final int approved;
  final int rejected;

  const LeaveRequests({
    required this.items,
    this.total = 0,
    this.pending = 0,
    this.approved = 0,
    this.rejected = 0,
  });

  @override
  List<Object?> get props => [items, total, pending, approved, rejected];
}

/// A leave application made on the phone that the server doesn't have yet.
class QueuedLeave extends Equatable {
  /// The outbox row, to retry or discard on the Sync page.
  final int taskId;
  final String leaveType;
  final DateTime? fromDate;
  final DateTime? toDate;
  final num numberOfDays;

  /// The server turned it down; [error] says why.
  final bool failed;
  final String? error;

  const QueuedLeave({
    required this.taskId,
    required this.leaveType,
    required this.fromDate,
    required this.toDate,
    required this.numberOfDays,
    required this.failed,
    this.error,
  });

  @override
  List<Object?> get props => [taskId, leaveType, fromDate, toDate, numberOfDays, failed, error];
}
