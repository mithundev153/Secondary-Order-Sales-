import 'package:secondary_sales/core/base/base_remote_data_source.dart';
import 'package:secondary_sales/core/network/api_client.dart';
import 'package:secondary_sales/core/network/api_endpoints.dart';
import 'package:secondary_sales/features/dashboard/data/models/dashboard_summary_model.dart';

abstract class DashboardRemoteDataSource {
  Future<DashboardSummaryModel> getSummary();
}

class DashboardRemoteDataSourceImpl extends BaseRemoteDataSource implements DashboardRemoteDataSource {
  DashboardRemoteDataSourceImpl({required ApiClient apiClient}) : super(apiClient);

  @override
  Future<DashboardSummaryModel> getSummary() => get(
    ApiEndpoints.dashboardSummary,
    parse: (data) => DashboardSummaryModel.fromJson(BaseRemoteDataSource.asMap(data)),
  );
}
