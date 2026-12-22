import 'package:dartz/dartz.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/core/offline/offline.dart';
import 'package:gbserp/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:gbserp/features/dashboard/domain/repositories/dashboard_repository.dart';

class GetDashboardSummaryUseCase {
  GetDashboardSummaryUseCase(this.repository);

  final DashboardRepository repository;

  Future<Either<Failure, Cached<DashboardSummary>>> call() => repository.getSummary();
}
