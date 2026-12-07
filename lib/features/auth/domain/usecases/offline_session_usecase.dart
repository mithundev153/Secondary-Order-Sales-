import 'package:dartz/dartz.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/features/auth/domain/entities/auth_user.dart';
import 'package:secondary_sales/features/auth/domain/repositories/auth_repository.dart';

/// The offline session: whether one is open, and turning it into a real one when online.
class OfflineSessionUseCase {
  OfflineSessionUseCase(this.repository);

  final AuthRepository repository;

  bool get isActive => repository.isOfflineSession;

  Future<Either<Failure, AuthUser>> resume() => repository.resumeOnlineSession();
}
