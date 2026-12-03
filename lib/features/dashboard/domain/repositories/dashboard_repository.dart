import 'package:dartz/dartz.dart';
import 'package:job_play/core/error/failures.dart';
import 'package:job_play/core/offline/offline.dart';
import 'package:job_play/features/dashboard/domain/entities/dashboard_summary.dart';

abstract class DashboardRepository {
  /// From the server when it can be reached (and saved), from the phone otherwise — with when it
  /// was saved, so the card can say "Saved on this phone · 9:14 AM".
  Future<Either<Failure, Cached<DashboardSummary>>> getSummary();
}
