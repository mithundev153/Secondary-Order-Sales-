import 'package:intl/intl.dart';
import 'package:secondary_sales/core/utils/json_parser.dart';
import 'package:secondary_sales/features/leave/domain/entities/leave_application.dart';
import 'package:secondary_sales/features/leave/domain/entities/leave_request.dart';
import 'package:secondary_sales/features/leave/domain/entities/leave_type.dart';

final _day = DateFormat('yyyy-MM-dd');

String _date(DateTime date) => _day.format(date);

class LeaveTypeModel extends LeaveType {
  const LeaveTypeModel({required super.id, required super.name});

  factory LeaveTypeModel.fromJson(Map<String, dynamic> json) => LeaveTypeModel(
    id: JsonParser.toInt(json['id']) ?? 0,
    name: JsonParser.toStringValue(json['name']) ?? '',
  );

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}

class LeaveRequestModel extends LeaveRequest {
  const LeaveRequestModel({
    required super.id,
    required super.leaveRef,
    required super.leaveType,
    required super.fromDate,
    required super.toDate,
    required super.numberOfDays,
    required super.status,
    required super.submittedDate,
    required super.approver,
    required super.canCancel,
  });

  factory LeaveRequestModel.fromJson(Map<String, dynamic> json) => LeaveRequestModel(
    id: JsonParser.toInt(json['id']) ?? 0,
    leaveRef: JsonParser.toStringValue(json['leave_ref']) ?? '',
    leaveType: JsonParser.toStringValue(json['leave_type']) ?? '',
    fromDate: JsonParser.toDateTime(json['from_date']),
    toDate: JsonParser.toDateTime(json['to_date']),
    numberOfDays: JsonParser.toNum(json['number_of_days']) ?? 0,
    status: JsonParser.toStringValue(json['status'] ?? json['state']) ?? '',
    submittedDate: JsonParser.toDateTime(json['submitted_date']),
    approver: JsonParser.toStringValue(json['approver']) ?? '',
    canCancel: JsonParser.toBool(json['can_cancel']) ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'leave_ref': leaveRef,
    'leave_type': leaveType,
    'from_date': fromDate == null ? null : _date(fromDate!),
    'to_date': toDate == null ? null : _date(toDate!),
    'number_of_days': numberOfDays,
    'status': status,
    'submitted_date': submittedDate?.toIso8601String(),
    'approver': approver,
    'can_cancel': canCancel,
  };
}

/// The list and its counts, counted from the rows (so the saved copy needs nothing else).
class LeaveRequestsModel extends LeaveRequests {
  const LeaveRequestsModel({
    required super.items,
    super.total,
    super.pending,
    super.approved,
    super.rejected,
  });

  factory LeaveRequestsModel.fromItems(List<LeaveRequestModel> items) {
    int count(String status) => items.where((r) => r.status == status).length;
    return LeaveRequestsModel(
      items: items,
      total: items.length,
      pending: count('pending_approval'),
      approved: count('approved'),
      rejected: count('rejected'),
    );
  }

  factory LeaveRequestsModel.fromJson(Map<String, dynamic> json) => LeaveRequestsModel.fromItems(
    (json['items'] as List? ?? const []).whereType<Map<String, dynamic>>().map(LeaveRequestModel.fromJson).toList(),
  );

  Map<String, dynamic> toJson() => {
    'items': [for (final item in items) (item as LeaveRequestModel).toJson()],
  };
}

/// The body of `POST /api/v1/leave/apply`.
extension LeaveApplicationJson on LeaveApplication {
  Map<String, dynamic> toJson() => {
    'leave_type_id': leaveTypeId,
    'from_date': _date(fromDate),
    'to_date': _date(toDate),
    'number_of_days': numberOfDays,
    'reason': reason.trim(),
    if (notes.trim().isNotEmpty) 'notes': notes.trim(),
    if (emergencyContact.trim().isNotEmpty) 'emergency_contact': emergencyContact.trim(),
  };
}
