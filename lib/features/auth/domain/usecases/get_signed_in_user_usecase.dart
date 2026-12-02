import 'package:job_play/features/auth/domain/entities/auth_user.dart';
import 'package:job_play/features/auth/domain/repositories/auth_repository.dart';

class GetSignedInUserUseCase {
  GetSignedInUserUseCase(this.repository);

  final AuthRepository repository;

  Future<AuthUser?> call() => repository.signedInUser();
}
