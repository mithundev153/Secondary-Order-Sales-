import 'package:dartz/dartz.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/auth/domain/entities/auth_user.dart';
import 'package:gbserp/features/auth/domain/repositories/auth_repository.dart';

class SignInUseCase {
  SignInUseCase(this.repository);

  final AuthRepository repository;

  Future<Either<Failure, AuthUser>> call({required String username, required String password}) =>
      repository.signIn(username: username.trim(), password: password);
}
