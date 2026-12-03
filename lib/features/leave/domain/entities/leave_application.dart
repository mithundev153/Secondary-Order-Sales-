import 'package:equatable/equatable.dart';

/// What the form sends to `POST /api/v1/leave/apply`.
class LeaveApplication extends Equatable {
  final int leaveTypeId;

  /// Shown on the Sync page and in "waiting to sync", e.g. "Sick leave".
  final String leaveTypeName;
  final DateTime fromDate;
  final DateTime toDate;
  final num numberOfDays;
  final String reason;
  final String notes;
  final String emergencyContact;

  const LeaveApplication({
    required this.leaveTypeId,
    required this.leaveTypeName,
    required this.fromDate,
    required this.toDate,
    required this.numberOfDays,
    required this.reason,
    this.notes = '',
    this.emergencyContact = '',
  });

  /// Calendar days from [from] to [to], both counted.
  static int daysBetween(DateTime from, DateTime to) =>
      DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays + 1;

  @override
  List<Object?> get props => [leaveTypeId, fromDate, toDate, numberOfDays, reason, notes, emergencyContact];
}
