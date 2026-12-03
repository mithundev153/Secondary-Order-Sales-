import 'package:dartz/dartz.dart';
import 'package:job_play/core/error/failures.dart';
import 'package:job_play/core/offline/offline.dart';
import 'package:job_play/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:job_play/features/dashboard/data/models/dashboard_summary_model.dart';
import 'package:job_play/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:job_play/features/dashboard/domain/repositories/dashboard_repository.dart';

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
