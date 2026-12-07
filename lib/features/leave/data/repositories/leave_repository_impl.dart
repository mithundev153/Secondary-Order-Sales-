import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/core/network/api_endpoints.dart';
import 'package:secondary_sales/core/offline/database/app_database.dart';
import 'package:secondary_sales/core/offline/offline.dart';
import 'package:secondary_sales/core/utils/json_parser.dart';
import 'package:secondary_sales/features/leave/data/datasources/leave_remote_data_source.dart';
import 'package:secondary_sales/features/leave/data/models/leave_models.dart';
import 'package:secondary_sales/features/leave/domain/entities/leave_application.dart';
import 'package:secondary_sales/features/leave/domain/entities/leave_request.dart';
import 'package:secondary_sales/features/leave/domain/entities/leave_type.dart';
import 'package:secondary_sales/features/leave/domain/repositories/leave_repository.dart';

/// Leave, offline-first: the types and the list are saved on the phone, and an application goes
/// through the outbox — sent at once when online, kept and sent later when not.
class LeaveRepositoryImpl implements LeaveRepository {
  LeaveRepositoryImpl({required this.remoteDataSource, required this.offline});

  final LeaveRemoteDataSource remoteDataSource;
  final OfflineFirst offline;

  /// The outbox's name for these changes.
  static const entity = 'leave';

  @override
  Future<Either<Failure, List<LeaveType>>> getLeaveTypes() => offline.read<List<LeaveTypeModel>>(
    key: 'leave_types',
    remote: remoteDataSource.getLeaveTypes,
    toJson: (types) => {'items': [for (final type in types) type.toJson()]},
    fromJson: (json) =>
        (json['items'] as List? ?? const []).whereType<Map<String, dynamic>>().map(LeaveTypeModel.fromJson).toList(),
    // Types hardly change: a day-old copy is fine, and the form opens without waiting.
    policy: FetchPolicy.cacheFirst,
    maxAge: const Duration(days: 1),
  );

  @override
  Future<Either<Failure, Cached<LeaveRequests>>> getLeaveRequests({int? year}) =>
      offline.readCached<LeaveRequestsModel>(
        key: 'leave_requests|${year ?? 'all'}',
        remote: () => remoteDataSource.getLeaveRequests(year: year),
        toJson: (requests) => requests.toJson(),
        fromJson: LeaveRequestsModel.fromJson,
      );

  @override
  Future<Either<Failure, SubmitOutcome>> apply(LeaveApplication application) => offline.submit(
    SyncRequest.create(
      entity: entity,
      endpoint: ApiEndpoints.leaveApply,
      body: application.toJson(),
      // Shown on the Sync page and in "waiting to sync".
      label: application.leaveTypeName,
    ),
  );

  @override
  Stream<List<QueuedLeave>> watchQueued() => offline.queue.watchEntity(entity).map(
    (tasks) => [
      for (final task in tasks)
        if (task.method == 'POST') _queued(task),
    ],
  );

  static QueuedLeave _queued(SyncTask task) {
    Map<String, dynamic> body;
    try {
      final decoded = jsonDecode(task.body ?? '{}');
      body = decoded is Map<String, dynamic> ? decoded : const {};
    } catch (_) {
      body = const {};
    }
    return QueuedLeave(
      taskId: task.id,
      leaveType: task.label ?? '',
      fromDate: JsonParser.toDateTime(body['from_date']),
      toDate: JsonParser.toDateTime(body['to_date']),
      numberOfDays: JsonParser.toNum(body['number_of_days']) ?? 0,
      failed: task.status == SyncTaskStatus.failed,
      error: task.lastError,
    );
  }
}
