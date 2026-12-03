import 'package:dartz/dartz.dart';
import 'package:job_play/core/error/failures.dart';
import 'package:job_play/core/offline/offline.dart';
import 'package:job_play/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:job_play/features/dashboard/domain/repositories/dashboard_repository.dart';

class GetDashboardSummaryUseCase {
  GetDashboardSummaryUseCase(this.repository);

  final DashboardRepository repository;

  Future<Either<Failure, Cached<DashboardSummary>>> call() => repository.getSummary();
}
