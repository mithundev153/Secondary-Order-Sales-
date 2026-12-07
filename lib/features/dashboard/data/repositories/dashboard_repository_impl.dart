import 'package:dartz/dartz.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/core/offline/offline.dart';
import 'package:secondary_sales/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:secondary_sales/features/dashboard/data/models/dashboard_summary_model.dart';
import 'package:secondary_sales/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:secondary_sales/features/dashboard/domain/repositories/dashboard_repository.dart';

/// The offline read in its simplest form — copy this for any screen that should open offline.
class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource remoteDataSource;
  final OfflineFirst offline;

  DashboardRepositoryImpl({required this.remoteDataSource, required this.offline});

  @override
  Future<Either<Failure, Cached<DashboardSummary>>> getSummary() => offline.readCached<DashboardSummaryModel>(
    key: 'dashboard_summary',
    remote: remoteDataSource.getSummary,
    toJson: (summary) => summary.toJson(),
    fromJson: DashboardSummaryModel.fromJson,
  );
}
