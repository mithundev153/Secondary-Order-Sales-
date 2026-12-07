import 'package:dartz/dartz.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/core/offline/offline.dart';
import 'package:secondary_sales/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:secondary_sales/features/dashboard/domain/repositories/dashboard_repository.dart';

class GetDashboardSummaryUseCase {
  GetDashboardSummaryUseCase(this.repository);

  final DashboardRepository repository;

  Future<Either<Failure, Cached<DashboardSummary>>> call() => repository.getSummary();
}
