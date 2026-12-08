import 'package:gbserp/features/auth/domain/entities/auth_user.dart';
import 'package:gbserp/features/auth/domain/repositories/auth_repository.dart';

class GetSignedInUserUseCase {
  GetSignedInUserUseCase(this.repository);

  final AuthRepository repository;

  Future<AuthUser?> call() => repository.signedInUser();
}
