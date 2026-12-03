import 'package:dartz/dartz.dart';
import 'package:job_play/core/error/failures.dart';
import 'package:job_play/features/auth/domain/entities/auth_user.dart';
import 'package:job_play/features/auth/domain/repositories/auth_repository.dart';

/// The offline session: whether one is open, and turning it into a real one when online.
class OfflineSessionUseCase {
  OfflineSessionUseCase(this.repository);

  final AuthRepository repository;

  bool get isActive => repository.isOfflineSession;

  Future<Either<Failure, AuthUser>> resume() => repository.resumeOnlineSession();
}
