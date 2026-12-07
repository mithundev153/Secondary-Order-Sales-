import 'package:dartz/dartz.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/core/offline/offline.dart';
import 'package:secondary_sales/features/dashboard/domain/entities/dashboard_summary.dart';

abstract class DashboardRepository {
  /// From the server when it can be reached (and saved), from the phone otherwise — with when it
  /// was saved, so the card can say "Saved on this phone · 9:14 AM".
  Future<Either<Failure, Cached<DashboardSummary>>> getSummary();
}
