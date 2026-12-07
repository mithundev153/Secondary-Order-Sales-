import 'package:secondary_sales/core/base/base_remote_data_source.dart';
import 'package:secondary_sales/core/network/api_client.dart';
import 'package:secondary_sales/core/network/api_endpoints.dart';
import 'package:secondary_sales/features/leave/data/models/leave_models.dart';

abstract class LeaveRemoteDataSource {
  Future<List<LeaveTypeModel>> getLeaveTypes();

  Future<LeaveRequestsModel> getLeaveRequests({int? year});
}

/// Reads only. Applying goes through the outbox (`OfflineFirst.submit`), so it works offline.
class LeaveRemoteDataSourceImpl extends BaseRemoteDataSource implements LeaveRemoteDataSource {
  LeaveRemoteDataSourceImpl({required ApiClient apiClient}) : super(apiClient);

  @override
  Future<List<LeaveTypeModel>> getLeaveTypes() => get(
    ApiEndpoints.leaveTypes,
    parse: (data) => BaseRemoteDataSource.asList(data).map(LeaveTypeModel.fromJson).toList(),
  );

  @override
  Future<LeaveRequestsModel> getLeaveRequests({int? year}) => get(
    ApiEndpoints.leaveRequests,
    query: {'year': ?year},
    parse: (data) =>
        LeaveRequestsModel.fromItems(BaseRemoteDataSource.asList(data).map(LeaveRequestModel.fromJson).toList()),
  );
}
